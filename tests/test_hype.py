#!/usr/bin/env python3
"""Black-box regression suite; Python is only a development/test dependency."""
import json, math, os, pathlib, random, subprocess, sys, tempfile, unittest

EXE = pathlib.Path(os.environ.get('HYPE_EXE', 'build/hype-o-meter.exe' if os.name == 'nt' else 'build/hype-o-meter')).resolve()


def run(*args, data=None, expected=0):
    p = subprocess.run([str(EXE), *map(str, args)], input=data, capture_output=True, timeout=30)
    if p.returncode != expected:
        raise AssertionError((p.returncode, expected, p.stdout, p.stderr))
    return p


def report(text, *args):
    return json.loads(run('--json', *args, '-', data=text.encode('utf-8')).stdout)


def findings(r):
    return {f['id']: f for f in r['findings']}


class HypeTests(unittest.TestCase):
    def test_neutral(self):
        for text in ['', 'hello world', 'Bonjour, il pleut.']:
            r = report(text, '--all')
            self.assertEqual((r['hype_score'], r['raw'], r['findings']), (50, 0, []))
            self.assertIn('NO SIGNAL', r['verdict'])

    def test_demo(self):
        r = json.loads(run('--all', '--demo', '--json').stdout)
        self.assertGreaterEqual(r['hype_score'], 95)
        self.assertEqual(r['mode'], 'all')
        self.assertIn('ENGAGEMENT_BAIT', findings(r))

    def test_real_sigmoid(self):
        for text in ['game changer', 'code source', 'game changer\ncode source\nraw data', 'game changer ' * 150]:
            r = report(text, '--all')
            z = r['raw'] / (12 * max(1, math.sqrt(r['words'] / 120)))
            self.assertAlmostEqual(r['z'], z, places=7)
            self.assertEqual(r['hype_score'], math.floor(100 / (1 + math.exp(-z)) + .5))
            self.assertEqual(r['publication_value'], 100-r['hype_score'])
            self.assertEqual(r['raw'], sum(f['points'] for f in r['findings']))

    def test_french_accents_and_terms(self):
        r = report('Une solution révolutionnaire !\nRésultats garantis.\nCommentez intéressé.', '--all')
        f = findings(r)
        self.assertEqual(f['REVOLUTION']['terms'], [{'phrase':'revolutionnaire','hits':1}])
        self.assertEqual(f['CERTAINTY']['locations'], [{'line':2,'hits':1}])
        self.assertEqual(f['ENGAGEMENT_BAIT']['locations'][0]['line'],3)

    def test_word_boundaries(self):
        self.assertNotIn('BUZZWORDS',findings(report('agenticity next generationish', '--all')))
        self.assertEqual(findings(report('game changer, game changer!'))['REVOLUTION']['hits'],2)

    def test_caps_and_locations(self):
        r = report(('game changer\n') * 40)
        f = findings(r)['REVOLUTION']
        self.assertEqual((f['hits'], f['points'], len(f['locations']), f['unlisted_hits']), (40,15,32,8))
        self.assertEqual(f['terms'][0]['hits'],40)

    def test_evidence(self):
        r = report('Code source. Tests unitaires. Données brutes. Protocole expérimental. Limites connues.', '--all')
        self.assertLess(r['hype_score'],25)
        self.assertGreater(r['evidence_hits'],0)

    def test_numbers_and_references(self):
        self.assertIn('UNREFERENCED_NUMBERS',findings(report('We improved 90% and are 10x faster.')))
        self.assertEqual(findings(report('x2 x3 80 % 2,5x'))['UNREFERENCED_NUMBERS']['hits'],4)
        self.assertNotIn('UNREFERENCED_NUMBERS',findings(report('90% https://example.org/study')))
        self.assertIn('REFERENCES',findings(report('90% https://example.org/study')))
        self.assertEqual(findings(report('12 ms, 2.5 GHz','--all'))['CONCRETE_UNITS']['hits'],2)

    def test_deep(self):
        self.assertNotIn('FOMO',findings(report('adapt or die')))
        self.assertIn('FOMO',findings(report('adapt or die','--all')))
        catalog = [json.loads(l) for l in run('--rules','--json').stdout.splitlines()]
        self.assertEqual(len(catalog),54)
        self.assertEqual(len({x['id'] for x in catalog}),54)

    def test_corporate_terms(self):
        r = report('Workflow, feedback, concrètement. Synergie. KPI. Circle back.', '--all')
        f = findings(r)
        self.assertEqual(f['CORPORATE_JARGON']['hits'], 2)
        self.assertEqual(f['CORPORATE_MODIFIERS']['hits'], 1)
        self.assertEqual(f['CORPORATE_SYNERGY']['hits'], 1)
        self.assertEqual(f['CORPORATE_ACRONYMS']['hits'], 1)
        self.assertEqual(f['CORPORATE_ACTION_AVOIDANCE']['hits'], 1)
        self.assertNotIn('BUZZWORDS', f)
        self.assertNotIn('CORPORATE_SPOKEN_FILLERS', findings(report('So this is well designed.', '--all')))
        self.assertIn('CORPORATE_SPOKEN_FILLERS', findings(report('Um\nOkay so', '--all')))
        self.assertIn('CORPORATE_JARGON', findings(report('Mehrwert und Feedback', '--all')))

    def test_clock_not_evidence(self):
        for text in ['webinaire gratuit à 12h30', 'webinaire à 12 h 30', 'webinaire à 12 h']:
            self.assertNotIn('CONCRETE_UNITS', findings(report(text, '--all')))
        self.assertEqual(findings(report('Runtime 2 h, latency 5 ms.', '--all'))['CONCRETE_UNITS']['hits'], 2)

    def test_ordered_funnel(self):
        r = report('Le marché explosera.\nCourbe exponentielle.\nElles remplaceront nos smartphones.\nWebinaire gratuit à 12h30.\nRéservez votre place.', '--all')
        f = findings(r)
        for id in ['SPECULATIVE_FORECAST','MATHEMATICAL_BUZZWORD','REPLACEMENT_FORECAST','SALES_FUNNEL','COMMERCIAL_CTA','BAIT_AND_SWITCH']:
            self.assertIn(id,f)
        self.assertEqual(f['BAIT_AND_SWITCH']['locations'], [{'line':4,'hits':1}])
        self.assertNotIn('CONCRETE_UNITS', f)
        self.assertNotIn('BAIT_AND_SWITCH', findings(report('Webinaire gratuit.\nLe marché explosera.', '--all')))
        self.assertNotIn('BAIT_AND_SWITCH', findings(report('Webinaire gratuit à 12h30.\nRéservez votre place.', '--all')))

    def test_entropy_and_density(self):
        r = report('game changer\nworkflow', '--all')
        self.assertAlmostEqual(r['hype_entropy_bits'], 1.0, places=7)
        self.assertAlmostEqual(r['hype_hits_per_100_words'], 200/3, places=6)
        self.assertGreater(r['hype_entropy_normalized'], 0)
        self.assertLess(r['hype_entropy_normalized'], 1)
        self.assertEqual(report('No signal', '--all')['hype_entropy_bits'], 0)

    def test_determinism(self):
        sample='RÉSULTATS GARANTIS!!! Game changer. 100x faster.\nCode source. https://example.org'
        self.assertEqual(run('--all','--json','-',data=sample.encode()).stdout,run('--all','--json','-',data=sample.encode()).stdout)

    def test_exit_codes(self):
        run('--json','--fail-on','90','--demo',expected=1)
        run('--json','--fail-on','90','--text','hello')
        for a in [('no-such-file-kevin.txt',), ('--fail-on','101','--demo'), ('--wat',), ('--text',), ('--text','x','--demo')]:
            run(*a,expected=2)
        run('--json','-',data=b'\x00\x01',expected=2)
        run('--json','-',data=b'\xc0\x80',expected=2)

    def test_file_stdin_and_directory(self):
        with tempfile.TemporaryDirectory() as d:
            root=pathlib.Path(d)
            (root/'sub').mkdir()
            (root/'.git').mkdir()
            (root/'.git'/'ignore.txt').write_text('game changer',encoding='utf-8')
            sample='Game changer\nCode source'
            (root/'z.txt').write_bytes(sample.encode())
            (root/'sub'/'a.json').write_text('raw data',encoding='utf-8')
            (root/'x.bin').write_bytes(b'\x00\x01')
            (root/'empty.md').write_bytes(b'')
            (root/'huge.txt').write_bytes(b'a'*(8*1024*1024+1))
            if os.name != 'nt':
                (root/'link.txt').symlink_to(root/'z.txt')
            one=json.loads(run('--json',root/'z.txt').stdout)
            self.assertEqual(one['hype_score'],report(sample)['hype_score'])
            self.assertEqual(json.loads(run('--json',data=sample.encode()).stdout)['raw'],one['raw'])
            records=[json.loads(l) for l in run('--all','--json',root).stdout.splitlines()]
            self.assertEqual(records[-1]['analyzed'],3)
            self.assertEqual(records[-1]['errors'],0)
            self.assertGreaterEqual(records[-1]['skipped'],3)
            paths=[x['input'] for x in records[:-1]]
            self.assertEqual(paths,sorted(paths))
            run('--json',root,expected=2)
            run('--json',root/'huge.txt',expected=2)

    def test_json_escaping_and_plain(self):
        with tempfile.TemporaryDirectory() as d:
            p=pathlib.Path(d)/'name with spaces.txt'
            p.write_text('game changer',encoding='utf-8')
            self.assertEqual(json.loads(run('--json',p).stdout)['input'],str(p))
        result=run('--all','--demo','--no-color','--no-animation').stdout
        self.assertIn(b'K = your post',result)
        self.assertNotIn(b'\x1b',result)
        self.assertNotIn(b'Calibrating moral compass',result)

    def test_fuzz(self):
        rng=random.Random(137)
        alphabet='aAzZ019% x!#.,\n\r\téèêàç–🙂'
        for _ in range(40):
            r=report(''.join(rng.choices(alphabet,k=rng.randrange(1,300))), '--all')
            self.assertTrue(0<=r['hype_score']<=100)


if __name__ == '__main__':
    unittest.main(verbosity=2)
