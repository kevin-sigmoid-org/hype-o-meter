module hype_rules
  use iso_fortran_env, only: real64
  implicit none
  integer, parameter :: nr=54, max_locations=32, max_bytes=8*1024*1024, max_terms=64
  type :: term
    character(:),allocatable :: raw, normalized
  end type
  type :: rule
    character(32) :: id=''
    character(72) :: label=''
    integer :: weight=0, cap=0
    logical :: deep=.false.
    character(:),allocatable :: phrases
    type(term),allocatable :: terms(:)
  end type
  type :: finding
    integer :: hits=0, nloc=0
    integer :: term_hits(max_terms)=0
    integer :: lines(max_locations)=0, occurrences(max_locations)=0
  end type
  type :: report
    type(finding) :: f(nr)
    integer :: words=0, lines=0, score=50, raw=0, hype_hits=0, evidence_hits=0
    real(real64) :: z=0.0_real64, entropy=0.0_real64, entropy_normalized=0.0_real64, hype_density=0.0_real64
  end type
  type(rule) :: rules(nr)
contains
  subroutine define(i,id,label,w,cap,deep,p)
    integer,intent(in)::i,w,cap
    character(*),intent(in)::id,label,p
    logical,intent(in)::deep
    integer::a,b,k,n,j
    rules(i)%id=id;rules(i)%label=label;rules(i)%weight=w;rules(i)%cap=cap
    rules(i)%deep=deep;rules(i)%phrases=p
    n=0
    if(len(p)>0)then
      n=1
      do j=1,len(p)
        if(p(j:j)=='|')n=n+1
      end do
    end if
    if(n>max_terms)error stop 'rule dictionary exceeds max_terms'
    allocate(rules(i)%terms(n));a=1
    do k=1,n
      b=index(p(a:),'|');if(b==0)b=len(p)-a+2
      rules(i)%terms(k)%raw=p(a:a+b-2)
      rules(i)%terms(k)%normalized=normalize(rules(i)%terms(k)%raw)
      a=a+b
    end do
  end subroutine
  subroutine init_rules()
    call define(1,'REVOLUTION','Revolutionary claims',5,3,.false., &
      'game changer|game changing|revolutionary|revolutionnaire|revolutionner|paradigm shift|change la donne|disrupt the industry|disrupting the industry|disruption totale|redefining the future|reinventing the wheel|change everything|change tout')
    call define(2,'CERTAINTY','Absolute certainty',6,3,.false., &
      'guaranteed results|guaranteed success|never fails|never fail|zero risk|risk free|100 percent guaranteed|infaillible|resultats garantis|succes garanti|sans aucun risque|ne peut pas echouer|works every time|fonctionne a tous les coups')
    call define(3,'HYPERBOLE','Superlatives and hyperbole',3,4,.false., &
      'unprecedented|mind blowing|incredible results|unbelievable results|insane results|groundbreaking|world class|unmatched|unparalleled|sans precedent|absolument incroyable|resultats incroyables|revolution sans precedent|hors du commun|spectacular results|exceptional results')
    call define(4,'BUZZWORDS','Hype-prone technical vocabulary',2,5,.false., &
      'ai powered|agentic ai|agentic|next gen|next generation|hyperautomation|web3 powered|blockchain powered|ai first|ai native|genai powered|prompt engineering revolution|intelligence augmentee|transformation digitale|disruptif|disruptive|solution innovante')
    call define(5,'SELF_PROMOTION','Self-congratulation formulae',3,3,.false., &
      'thrilled to announce|excited to announce|proud to announce|humbled to announce|humbled and honored|incredibly proud|honored to share|fier de vous annoncer|ravi de vous annoncer|heureux de vous annoncer|immense fierte|honore de partager|what a journey|quelle aventure')
    call define(6,'ENGAGEMENT_BAIT','Engagement bait',7,3,.false., &
      'comment interested|comment yes|comment below|comment ai|drop a comment|drop a fire|type yes|like and share|tag a friend|link in comments|link in the comments|commentez interesse|commentez oui|ecrivez interesse|lien en commentaire|lien en commentaires|likez et partagez|identifiez un ami')
    call define(7,'URGENCY','Scarcity and urgency',5,3,.false., &
      'limited spots|limited seats|only today|last chance|act now|before it s too late|don t miss out|spots are limited|offer expires|derniere chance|places limitees|plus que quelques places|offre limitee|aujourd hui seulement|avant qu il ne soit trop tard|ne ratez pas')
    call define(8,'GURU','Secret knowledge and guru formulae',4,3,.false., &
      'secret sauce|nobody tells you|what nobody tells you|they don t want you to know|one simple trick|the only framework you need|hidden secret|ce que personne ne vous dit|personne ne vous en parle|secret bien garde|une seule astuce|la methode secrete|le secret des meilleurs')
    call define(9,'VAGUE_VALUE','Vague business outcomes',3,4,.false., &
      'unlock your potential|unlock the potential|drive innovation|maximize impact|supercharge productivity|transform your business|take it to the next level|unleash the power|seamless experience|booster votre productivite|liberer votre potentiel|passer au niveau superieur|transformer votre business|creer de la valeur|sans friction')
    call define(10,'SALES_FUNNEL','Sales funnel signals',4,3,.false., &
      'free masterclass|book a call|schedule a discovery call|dm me|direct message me|free strategy call|free webinar|join my community|sign up now|masterclass gratuite|appel decouverte|reserve ton appel|reservez votre appel|mp moi|envoie moi un mp|webinaire gratuit|rejoins ma communaute')
    call define(11,'ZERO_EFFORT','Effortless success promises',7,3,.false., &
      'zero effort|without lifting a finger|get rich quick|passive income on autopilot|make money while you sleep|no skills required|no experience needed|without doing anything|sans aucun effort|sans rien faire|devenir riche rapidement|gagner de l argent en dormant|aucune competence requise|sans aucune experience')
    call define(12,'AUTHORITY','Unqualified authority claims',4,3,.true., &
      'world s first|world s best|industry leader|number one solution|the ultimate solution|only solution|best in class|market leader|premier au monde|meilleur au monde|leader mondial|leader du marche|solution ultime|seule solution|numero un')
    call define(13,'SOCIAL_PROOF','Social proof formulae',2,3,.true., &
      'trusted by|thousands of happy customers|everyone is talking about|going viral|millions of users|join thousands|ils nous font confiance|des milliers de clients satisfaits|tout le monde en parle|des millions d utilisateurs|fait le buzz')
    call define(14,'REPLACEMENT','Human obsolescence claims',6,3,.true., &
      'replace your entire team|replace all developers|developers are obsolete|developers are dead|coding is dead|qa is dead|no more developers|the end of programming|remplacer toute votre equipe|fin des developpeurs|les developpeurs sont morts|le code est mort|plus besoin de developpeurs')
    call define(15,'FOMO','Fear of missing out',5,3,.true., &
      'adapt or die|left behind|fall behind|everyone else is already|don t get left behind|future proof yourself|you cannot afford to ignore|adapte toi ou meurs|adaptez vous ou disparaissez|vous serez depasses|vous allez rater le coche|ne restez pas a la traine')
    call define(16,'JOURNEY','LinkedIn storytelling templates',2,3,.true., &
      'let that sink in|read that again|here s what i learned|here is what i learned|i was today years old|i failed so you don t have to|agree or disagree|thoughts on this|relisez cette phrase|voici ce que j ai appris|j ai echoue pour vous|et vous qu en pensez vous')
    call define(17,'EXCLAMATION','Excessive exclamation marks',2,3,.true.,'')
    call define(18,'CAPS','Long all-uppercase words',2,3,.true.,'')
    call define(19,'HASHTAGS','Hashtag clusters',2,3,.true.,'')
    call define(20,'UNREFERENCED_NUMBERS','Percentages/multipliers without reference marker',5,3,.false.,'')
    call define(21,'REPRODUCIBILITY','Reproduction and methodology markers',-5,3,.false., &
      'steps to reproduce|how to reproduce|reproducible|reproduction steps|reproduction script|reproducibility|experimental protocol|protocole experimental|reproductible|etapes de reproduction|procedure de reproduction|script de reproduction')
    call define(22,'SOURCE_CODE','Source code and repository markers',-4,3,.false., &
      'github com|gitlab com|codeberg org|source code|code source|source repository|public repository|depot public|repository url|depot git')
    call define(23,'MEASUREMENT','Measurement methodology markers',-4,3,.false., &
      'sample size|confidence interval|standard deviation|median latency|median time|p95 latency|p99 latency|control group|baseline measurement|raw measurements|taille de l echantillon|intervalle de confiance|ecart type|latence mediane|groupe temoin|mesures brutes')
    call define(24,'LIMITATIONS','Explicit limitations and trade-offs',-5,3,.false., &
      'known limitations|known limitation|does not support|not supported|cannot guarantee|not guaranteed|trade off|trade offs|limites connues|limitations connues|ne prend pas en charge|non pris en charge|ne garantit pas|compromis technique|limite de cette approche|limitation de cette approche')
    call define(25,'TESTS','Concrete test and validation markers',-3,3,.false., &
      'test case|test cases|unit tests|integration tests|regression tests|test suite|test report|assertion failed|test coverage report|cas de test|tests unitaires|tests d integration|tests de regression|rapport de test|suite de tests')
    call define(26,'REFERENCES','Explicit references or citation markers',-3,3,.false.,'')
    call define(27,'COMMANDS','Runnable command markers',-4,3,.false., &
      'pip install|python -m|git clone|docker run|docker compose|mvn test|npm install|npm test|cargo test|go test|make test|gradle test|gfortran|pytest|curl -')
    call define(28,'FAILURES','Failure and diagnostic markers',-3,3,.true., &
      'stack trace|failed test|failed tests|non zero exit|error code|failure case|known bug|issue reproduced|test failed|trace d erreur|code d erreur|cas d echec|bug connu|test en echec')
    call define(29,'ENVIRONMENT','Environment and version markers',-2,3,.true., &
      'test environment|hardware configuration|software version|compiler version|operating system version|version du compilateur|environnement de test|configuration materielle|version logicielle|version du systeme')
    call define(30,'DATA','Data availability markers',-4,3,.true., &
      'raw data|dataset available|download the dataset|public dataset|data available|open data|donnees brutes|jeu de donnees public|donnees disponibles|telecharger le jeu de donnees')
    call define(31,'LICENSE','Explicit open-source license markers',-2,2,.true., &
      'mit license|apache license|bsd license|gpl license|licensed under mit|licence mit|licence apache|licence bsd|licence gpl')
    call define(32,'COUNTEREXAMPLE','Counterexample and uncertainty markers',-4,3,.true., &
      'counterexample|counter example|margin of error|uncertainty estimate|may not generalize|not statistically significant|contre exemple|marge d erreur|incertitude de mesure|non significatif|ne se generalise pas')
    call define(33,'CONCRETE_UNITS','Numeric measurements with physical/time units',-2,4,.true.,'')
    call define(34,'ABSOLUTE_GENERALIZATION','Sweeping generalizations',4,3,.true., &
      'everyone knows|every single company|all developers|no one can|always works|everyone needs|all you need is|tout le monde sait|toutes les entreprises|tous les developpeurs|personne ne peut|fonctionne toujours|il suffit de')
    call define(35,'BENCHMARK','Benchmark artifacts and comparisons',-3,3,.true., &
      'benchmark results|benchmark script|benchmark report|benchmark dataset|comparison table|performance profile|profil de performance|rapport de benchmark|script de benchmark|resultats du benchmark|tableau comparatif')
    call define(36,'METRIC_WITHOUT_METHOD','Vanity metric formulae',3,3,.true., &
      'skyrocket your roi|10x productivity|10x your productivity|10x faster|100x faster|double your revenue|triple your revenue|multiplier votre productivite|doubler votre chiffre d affaires|tripler votre chiffre d affaires|productivite decuplee')
    ! Corporate vocabulary: independently regrouped, low weights for ordinary words.
    ! Inspired by Kevin Sigmoid's meeting-entropy corpus (FR/EN/DE/universal).
    call define(37,'CORPORATE_SYNERGY','Corporate synergy rhetoric; jargon, not a factual finding',3,3,.false., &
      'synergy|synergies|synergistic|synergie|effet de synergie|synergieeffekte|synergien|synergetisch')
    call define(38,'CORPORATE_JARGON','Corporate and management jargon; context may be legitimate',1,5,.true., &
      'process|deadline|feedback|workflow|brainstorming|asap|le call|le meeting|mehrwert|ganzheitlich|nachhaltig|kernkompetenz|zukunftsorientiert|ergebnisorientiert|meeting|call|performance')
    call define(39,'CORPORATE_ACRONYMS','Corporate acronym vocabulary; not evidence of dishonesty',1,5,.true., &
      'kpi|roi|okr|sla|mvp|poc|eod|cob|fyi')
    call define(40,'CORPORATE_TIME_FILLER','Vague timing and connective corporate phrases',1,4,.true., &
      'donc voila|au niveau de|par rapport a ca|dans cette dynamique|aller de l avant|en termes de|a ce stade|sur ce sujet|going forward|at the end of the day|in due course|at this point in time|zeitnah|perspektivisch|mittelfristig|auf absehbare zeit')
    call define(41,'CORPORATE_CONSENSUS','Formulaic agreement and alignment signals',2,3,.true., &
      'tout le monde est aligne|on est tous d accord|c est clair pour tout le monde|vous voyez ce que je veux dire|does that make sense|are we aligned|everyone on the same page|da sind wir uns einig|das sehen wir alle so|wie besprochen')
    call define(42,'CORPORATE_MODIFIERS','Rhetorical fillers; weak signals, not false statements',1,4,.true., &
      'clairement|concretement|evidemment|naturellement|forcement|basically|essentially|literally|actually|honestly|c est une bonne question|tout a fait|absolument|effectivement')
    call define(43,'CORPORATE_ACTION_AVOIDANCE','Deferral and noncommittal action formulae',2,3,.true., &
      'circle back|touch base|take offline|park that|revisit later|on va faire le point|je reviens vers toi|c est note|on en reparle')
    call define(44,'CORPORATE_POETRY','Management metaphors and figurative corporate language',2,3,.true., &
      'move the needle|boil the ocean|low hanging fruit|deep dive|drill down|peel the onion')
    call define(45,'CORPORATE_TECH_JARGON','Tech-business jargon; ordinary technical usage is possible',1,5,.true., &
      'disrupt|pivot|scale|leverage|ecosystem|paradigm|blockchain|ecosysteme|scalabilite')
    call define(46,'CORPORATE_MEETING_META','Meeting logistics and remote-call boilerplate',1,3,.true., &
      'sorry i was on mute|can everyone see my screen|can you hear me|let me share my screen|pre meeting|post meeting|sync|standup|retrospective about the retrospective')
    call define(47,'CORPORATE_SPOKEN_FILLERS','Standalone oral fillers only; no ordinary prose penalty',1,3,.true., &
      'um|uh|so|well|right|okay so')
    call define(48,'CORPORATE_DELIVERABLES','Corporate action-item vocabulary; weak signal',1,4,.true., &
      'action items|next steps|follow up|deliverables|takeaways')
    call define(49,'SPECULATIVE_FORECAST','Strong growth forecasts; not a prediction fact check',4,3,.true., &
      'le marche explosera|le marche va exploser|ca va monter fort|croissance fulgurante|explosion du marche|the market will explode|explosive growth|the next big thing|going to explode|will dominate the market|der markt wird explodieren')
    call define(50,'MATHEMATICAL_BUZZWORD','Mathematical growth rhetoric; may describe real mathematics',3,2,.true., &
      'courbe exponentielle|croissance exponentielle|exponential growth|exponential curve|hockey stick growth|exponentielles wachstum|exponentialkurve')
    call define(51,'REPLACEMENT_FORECAST','Categorical technology replacement forecasts; no fact check',4,2,.true., &
      'remplaceront nos smartphones|remplacera nos smartphones|remplacera le smartphone|remplaceront le smartphone|will replace smartphones|will replace our phones|will replace the smartphone|will make smartphones obsolete|la fin du smartphone')
    call define(52,'COMMERCIAL_CTA','Invitation to register or purchase; commercial signal only',3,3,.true., &
      'reservez votre place|reserve ta place|inscrivez vous maintenant|inscris toi|reservez votre siege|register now|reserve your spot|save your seat|book your spot|sign up today|jetzt anmelden|platz sichern')
    call define(53,'BAIT_AND_SWITCH','Hype followed by commercial CTA; ordered pattern, not intent',5,1,.true.,'')
    call define(54,'COMMERCIAL_PIVOT','Transition from topic to promotion; weak funnel marker',2,2,.true., &
      'je vous montre ca|je vous montre comment|je vous explique tout|i ll show you how|i will show you how|learn how in my webinar|decouvrez comment dans mon|rendez vous au webinaire')
  end subroutine
  pure logical function alnum(c)
    character,intent(in)::c
    integer::v
    v=iachar(c);alnum=(v>=48.and.v<=57).or.(v>=65.and.v<=90).or.(v>=97.and.v<=122)
  end function
  pure logical function digit(c)
    character,intent(in)::c
    digit=c>='0'.and.c<='9'
  end function
  pure function lower(s) result(t)
    character(*),intent(in)::s
    character(len(s))::t
    integer::i,v
    t=s
    do i=1,len(s)
      v=iachar(s(i:i));if(v>=65.and.v<=90)t(i:i)=achar(v+32)
    end do
  end function
  ! ASCII token boundaries, with common Western European UTF-8 accents folded.
  function normalize(s) result(t)
    character(*),intent(in)::s
    character(:),allocatable::t
    character(len(s)+2)::b
    character::c
    integer::i,k,v,w
    b=' ';k=1;i=1
    do while(i<=len(s))
      v=iachar(s(i:i));c=' '
      if(v<128)then
        if(alnum(s(i:i)))c=lower(s(i:i))
      else if(v==195.and.i<len(s))then
        i=i+1;w=iachar(s(i:i))
        select case(w)
        case(128:133,160:165);c='a'
        case(135,167);c='c'
        case(136:139,168:171);c='e'
        case(140:143,172:175);c='i'
        case(145,177);c='n'
        case(146:150,178:182);c='o'
        case(153:156,185:188);c='u'
        case(157,189,191);c='y'
        end select
      else if(v>=192)then
        ! Consume the rest of an unhandled UTF-8 code point.
        do while(i<len(s))
          w=iachar(s(i+1:i+1));if(w<128.or.w>191)exit
          i=i+1
        end do
      end if
      if(c/=' '.or.b(k:k)/=' ')then
        k=k+1;b(k:k)=c
      end if
      i=i+1
    end do
    if(b(k:k)/=' ')k=k+1
    t=b(:k)
  end function
  pure integer function words_in(s) result(n)
    character(*),intent(in)::s
    integer::i
    n=0
    do i=2,len(s)
      if(s(i:i)/=' '.and.s(i-1:i-1)==' ')n=n+1
    end do
  end function
  integer function token_count(t,p) result(n)
    character(*),intent(in)::t,p
    integer::start,k
    n=0;if(len(p)<=1)return
    start=1
    do while(start<=len(t)-len(p)+1)
      k=index(t(start:),p);if(k==0)exit
      n=n+1;start=start+k+len(p)-2
    end do
  end function
  integer function phrase_count(t,dict) result(n)
    character(*),intent(in)::t,dict
    character(:),allocatable::p
    integer::a,b
    n=0;a=1
    do while(a<=len(dict))
      b=index(dict(a:),'|');if(b==0)b=len(dict)-a+2
      p=normalize(dict(a:a+b-2));a=a+b
      n=n+token_count(t,p)
    end do
  end function
  pure logical function is_letter(c)
    character,intent(in)::c
    is_letter=(c>='a'.and.c<='z').or.(c>='A'.and.c<='Z')
  end function
  integer function caps_count(s) result(n)
    character(*),intent(in)::s
    integer::i,j,k
    n=0;i=1
    do while(i<=len(s))
      if(.not.is_letter(s(i:i)))then
        i=i+1;cycle
      end if
      j=i;k=0
      do while(j<=len(s))
        if(.not.is_letter(s(j:j)))exit
        if(s(j:j)>='A'.and.s(j:j)<='Z')k=k+1
        j=j+1
      end do
      if(j-i>=5.and.k==j-i)n=n+1
      i=j
    end do
  end function
  integer function references(s) result(n)
    character(*),intent(in)::s
    character(:),allocatable::t
    integer::i,k
    t=lower(s);n=0;i=1
    do while(i<=len(t))
      k=index(t(i:),'http');if(k==0)exit
      i=i+k-1
      if(index(t(i:),'https://')==1.or.index(t(i:),'http://')==1)n=n+1
      i=i+4
    end do
    n=n+phrase_count(normalize(s),'doi org|arxiv org|isbn|bibliography|bibliographie|references bibliographiques')
    if(index(t,'source:')>0.or.index(t,'source :')>0.or.index(t,'reference:')>0.or.index(t,'reference :')>0)n=n+1
  end function
  integer function numeric_count(s,units) result(n)
    character(*),intent(in)::s
    logical,intent(in)::units
    character(:),allocatable::t,u
    integer::i,j,k,l
    logical::prefix
    t=lower(s);l=len(t);n=0;i=1
    do while(i<=l)
      prefix=.false.
      if(.not.digit(t(i:i)))then
        if(.not.units.and.t(i:i)=='x'.and.i<l)then
          if(digit(t(i+1:i+1)))then
            prefix=.true.
          end if
        end if
        if(.not.prefix)then
          i=i+1;cycle
        end if
      end if
      if(i>1)then
        if(alnum(t(i-1:i-1)))then
          i=i+1;cycle
        end if
      end if
      j=i;if(prefix)j=j+1
      do while(j<=l)
        if(digit(t(j:j)))then
          j=j+1
        else if((t(j:j)=='.'.or.t(j:j)==',').and.j<l)then
          if(.not.digit(t(j+1:j+1)))exit
          j=j+1
        else
          exit
        end if
      end do
      if(prefix)then
        if(j>l)then
          n=n+1
        else if(.not.alnum(t(j:j)))then
          n=n+1
        end if
        i=j;cycle
      end if
      k=j
      do while(k<=l)
        if(t(k:k)/=' '.and.t(k:k)/=achar(9))exit
        k=k+1
      end do
      if(k<=l)then
        if(.not.units)then
          if(t(k:k)=='%')then
            n=n+1
          else if(t(k:k)=='x')then
            if(k==l)then
              n=n+1
            else if(.not.alnum(t(k+1:k+1)))then
              n=n+1
            end if
          end if
        else
          j=k
          do while(j<=l)
            if(.not.is_letter(t(j:j)))exit
            j=j+1
          end do
          u=t(k:j-1)
          select case(u)
          case('ms','us','ns','s','sec','secs','second','seconds','seconde','secondes','min','minutes','h','hours','heures', &
               'kb','mb','gb','tb','kib','mib','gib','hz','khz','mhz','ghz','fps','w','kw','mm','cm','km')
            if(u=='h')then
              k=j
              do while(k<=l)
                if(t(k:k)/=' '.and.t(k:k)/=achar(9))exit
                k=k+1
              end do
              if(k<=l)then
                if(digit(t(k:k)))then
                  do while(k<=l)
                    if(.not.digit(t(k:k)))exit
                    k=k+1
                  end do
                  j=k; i=j; cycle ! clock-like 12h30 / 12 h 30 is not technical evidence
                end if
              end if
              ! On event/booking lines, an hour by itself is logistics, not a benchmark.
              if(phrase_count(normalize(s),'webinaire|webinar|reservation|reservez|inscription|register|rendez vous|at|vers')>0)then
                i=max(i+1,j);cycle
              end if
            end if
            n=n+1
          end select
        end if
      end if
      i=max(i+1,j)
    end do
  end function
  subroutine add_hit(f,n,line)
    type(finding),intent(inout)::f
    integer,intent(in)::n,line
    if(n<=0)return
    f%hits=f%hits+n
    if(f%nloc<max_locations)then
      f%nloc=f%nloc+1;f%lines(f%nloc)=line;f%occurrences(f%nloc)=n
    end if
  end subroutine
  pure integer function points(i,f) result(n)
    integer,intent(in)::i
    type(finding),intent(in)::f
    n=rules(i)%weight*min(f%hits,rules(i)%cap)
  end function
  pure real(real64) function sigmoid(z) result(s)
    real(real64),intent(in)::z
    real(real64)::e
    if(z>=0.0_real64)then
      s=1.0_real64/(1.0_real64+exp(-z))
    else
      e=exp(z);s=e/(1.0_real64+e)
    end if
  end function
  subroutine analyze(s,deep,r)
    character(*),intent(in)::s
    logical,intent(in)::deep
    type(report),intent(out)::r
    character(:),allocatable::line,t
    integer::i,j,a,b,n,excl,hash,refs,k,h,active_positive
    logical::prior_hype, line_hype, line_cta
    real(real64)::prob
    r=report();a=1;prior_hype=.false.
    do while(a<=len(s))
      b=index(s(a:),achar(10));if(b==0)b=len(s)-a+2
      line=s(a:a+b-2);a=a+b
      if(len(line)>0)then
        if(line(len(line):)==achar(13))line=line(:len(line)-1)
      end if
      r%lines=r%lines+1;t=normalize(line);r%words=r%words+words_in(t)
      line_hype=.false.;line_cta=.false.
      do i=1,nr
        if(rules(i)%deep.and..not.deep)cycle
        n=0
        do k=1,size(rules(i)%terms)
          h=token_count(t,rules(i)%terms(k)%normalized)
          if(i==47.and.t/=rules(i)%terms(k)%normalized)h=0
          r%f(i)%term_hits(k)=r%f(i)%term_hits(k)+h
          n=n+h
        end do
        call add_hit(r%f(i),n,r%lines)
        if(n>0)then
          select case(i)
          case(1,2,3,7,9,11,14,15,36,49,50,51);line_hype=.true.
          case(10,52);line_cta=.true.
          end select
        end if
      end do
      ! A prior line containing a strong hype cue, followed by a commercial invitation.
      if(deep.and.prior_hype.and.line_cta.and.r%f(53)%hits==0)call add_hit(r%f(53),1,r%lines)
      prior_hype=prior_hype.or.line_hype
      call add_hit(r%f(20),numeric_count(line,.false.),r%lines)
      refs=references(line);call add_hit(r%f(26),refs,r%lines)
      if(deep)then
        excl=0;hash=0
        do j=1,len(line)
          if(line(j:j)=='!')excl=excl+1
          if(line(j:j)=='#'.and.j<len(line))then
            if(alnum(line(j+1:j+1)))hash=hash+1
          end if
        end do
        if(excl>=3)call add_hit(r%f(17),excl/3,r%lines)
        call add_hit(r%f(18),caps_count(line),r%lines)
        if(hash>=3)call add_hit(r%f(19),hash/3,r%lines)
        call add_hit(r%f(33),numeric_count(line,.true.),r%lines)
      end if
    end do
    ! A reference marker anywhere is sufficient to suppress this heuristic.
    ! This does not imply that the reference substantiates the claim.
    if(r%f(26)%hits>0)r%f(20)=finding()
    do i=1,nr
      r%raw=r%raw+points(i,r%f(i))
      if(rules(i)%weight>0)then
        r%hype_hits=r%hype_hits+r%f(i)%hits
      else
        r%evidence_hits=r%evidence_hits+r%f(i)%hits
      end if
    end do
    ! Shannon entropy over the positive rule-family hit distribution (in bits).
    ! Normalize against all active positive families, not just those hit.
    active_positive=count(rules%weight>0.and.(.not.rules%deep.or.deep))
    if(r%hype_hits>0)then
      do i=1,nr
        if(rules(i)%weight<=0.or.r%f(i)%hits<=0)cycle
        prob=real(r%f(i)%hits,real64)/real(r%hype_hits,real64)
        r%entropy=r%entropy-prob*log(prob)/log(2.0_real64)
      end do
      if(active_positive>1)r%entropy_normalized=r%entropy/log(real(active_positive,real64))*log(2.0_real64)
    end if
    r%hype_density=100.0_real64*real(r%hype_hits,real64)/real(max(1,r%words),real64)
    r%z=real(r%raw,real64)/(12.0_real64*max(1.0_real64,sqrt(real(r%words,real64)/120.0_real64)))
    r%score=nint(100.0_real64*sigmoid(r%z))
  end subroutine
  function verdict(r) result(s)
    type(report),intent(in)::r
    character(:),allocatable::s
    if(r%hype_hits+r%evidence_hits==0)then
      s='NO SIGNAL. KEVIN REFUSES TO GUESS.'
    else if(r%score>=95)then
      s='COULD HAVE BEEN A THOUGHT.'
    else if(r%score>=80)then
      s='PLEASE STEP AWAY FROM THE PUBLISH BUTTON.'
    else if(r%score>=65)then
      s='MORE SUBSTANCE, LESS THEATRE.'
    else if(r%score>=45)then
      s='MIXED SIGNAL. THE JURY IS OUT.'
    else if(r%score>=25)then
      s='SOME ACTUAL WORK DETECTED.'
    else
      s='KEVIN HAS NOTHING TO COMPLAIN ABOUT. SUSPICIOUS.'
    end if
  end function
end module
