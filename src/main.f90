module hype_cli
  use iso_fortran_env, only: output_unit,error_unit,int64
  use iso_c_binding, only: c_int,c_char,c_null_char
  use hype_rules
  implicit none
  interface
    integer(c_int) function hype_kind(p) bind(C)
      import c_int,c_char
      character(c_char),intent(in)::p(*)
    end function
    integer(c_int) function hype_scan_begin(p) bind(C)
      import c_int,c_char
      character(c_char),intent(in)::p(*)
    end function
    integer(c_int) function hype_scan_next(p,cap) bind(C)
      import c_int,c_char
      character(c_char),intent(out)::p(*)
      integer(c_int),value::cap
    end function
    integer(c_int) function hype_scan_skipped() bind(C)
      import c_int
    end function
    integer(c_int) function hype_scan_errors() bind(C)
      import c_int
    end function
    subroutine hype_scan_end() bind(C)
    end subroutine
    integer(c_int) function hype_tty(fd) bind(C)
      import c_int
      integer(c_int),value::fd
    end function
    integer(c_int) function hype_ansi() bind(C)
      import c_int
    end function
    subroutine hype_sleep(ms) bind(C)
      import c_int
      integer(c_int),value::ms
    end subroutine
    integer(c_int) function hype_read_stdin(p,cap) bind(C)
      import c_int,c_char
      character(c_char),intent(out)::p(*)
      integer(c_int),value::cap
    end function
    subroutine c_exit(status) bind(C,name='exit')
      import c_int
      integer(c_int),value::status
    end subroutine
  end interface
  character,parameter::esc=achar(27)
  logical::deep=.false.,json=.false.,quiet=.false.,animate=.true.,color=.false.,rulelist=.false.
  integer::threshold=-1
  contains
  subroutine finish(status)
    integer,intent(in)::status
    flush(output_unit);flush(error_unit);call c_exit(int(status,c_int))
  end subroutine
  function istr(n) result(s)
    integer,intent(in)::n
    character(:),allocatable::s
    character(32)::b
    write(b,'(i0)')n;s=trim(b)
  end function
  function rstr(x) result(s)
    real(real64),intent(in)::x
    character(:),allocatable::s
    character(64)::b
    write(b,'(f24.8)')x;s=trim(adjustl(b))
  end function
  function arg(i) result(s)
    integer,intent(in)::i
    character(:),allocatable::s
    integer::n,status
    call get_command_argument(i,length=n,status=status)
    if(status/=0)call die('cannot read argument')
    allocate(character(n)::s);call get_command_argument(i,value=s,status=status)
    if(status/=0)call die('cannot read argument')
  end function
  ! Strict UTF-8 validation; controls except tab, LF, CR and form feed are binary.
  logical function text_valid(s) result(ok)
    character(*),intent(in)::s
    integer::i,j,b,c,n,cp,mincp
    ok=.false.;i=1
    do while(i<=len(s))
      b=iachar(s(i:i));n=0;cp=b;mincp=0
      if(b<128)then
        if((b<32.and.b/=9.and.b/=10.and.b/=13.and.b/=12).or.b==127)return
      else if(b>=194.and.b<=223)then
        n=1;cp=b-192;mincp=128
      else if(b>=224.and.b<=239)then
        n=2;cp=b-224;mincp=2048
      else if(b>=240.and.b<=244)then
        n=3;cp=b-240;mincp=65536
      else
        return
      end if
      if(i+n>len(s))return
      do j=1,n
        c=iachar(s(i+j:i+j));if(c<128.or.c>191)return
        cp=cp*64+c-128
      end do
      if(cp<mincp.or.cp>1114111.or.(cp>=55296.and.cp<=57343))return
      i=i+n+1
    end do
    ok=.true.
  end function
  function visible(s) result(t)
    character(*),intent(in)::s
    character(:),allocatable::t
    integer::i,b
    character(2)::h
    t=''
    do i=1,len(s)
      b=iachar(s(i:i))
      if(b<32.or.b==127)then
        write(h,'(z2.2)')b;t=t//achar(92)//'x'//h
      else
        t=t//s(i:i)
      end if
    end do
  end function
  function quote(s) result(t)
    character(*),intent(in)::s
    character(:),allocatable::t
    integer::i,b
    character(4)::h
    logical::valid
    valid=text_valid(s);t='"'
    do i=1,len(s)
      b=iachar(s(i:i))
      select case(b)
      case(34,92);t=t//achar(92)//s(i:i)
      case(0:31,127)
        write(h,'(z4.4)')b;t=t//achar(92)//'u'//h
      case default
        if(b>=128.and..not.valid)then
          write(h,'(z4.4)')b;t=t//achar(92)//'u'//h
        else
          t=t//s(i:i)
        end if
      end select
    end do
    t=t//'"'
  end function
  function paint(s,code) result(t)
    character(*),intent(in)::s,code
    character(:),allocatable::t
    t=s
    if(color)t=esc//'['//code//'m'//s//esc//'[0m'
  end function
  subroutine die(s)
    character(*),intent(in)::s
    write(error_unit,'(a)')'Kevin: '//visible(s);call finish(2)
  end subroutine
  subroutine help()
    print '(a)', 'KEVIN SIGMOID SYSTEMS // HYPE-O-METER 1.1.0', &
      'No AI was required to detect your AI bullshit.', '', &
      'Usage:', &
      '  hype-o-meter [options] FILE ...', &
      '  hype-o-meter [options] --text "A post to judge"', &
      '  hype-o-meter [options] -                 # stdin', &
      '  hype-o-meter --all DIRECTORY             # recursive text scan', &
      '  hype-o-meter --demo', &
      '  hype-o-meter --rules [--json]', '', &
      'Options:', &
      '  --all, --deep   Enable all 54 rules and recursive scanning.', &
      '  --json          JSON Lines (one record per input; directory summary last).', &
      '  --quiet         No animation, color, or banner; keep the findings.', &
      '  --no-animation  Disable ASCII animations.', &
      '  --no-color      Disable ANSI colors.', &
      '  --fail-on N     Exit 1 if any score >= N (0..100); errors exit 2.', &
      '  --text TEXT     Analyze literal text; do not treat it as a filename.', &
      '  --rules         Print the rule catalog and weights.', &
      '  --demo          Analyze a completely fabricated LinkedIn post.', &
      '  --version       Print the version.', &
      '  --              Treat remaining arguments as paths.', '', &
      'No network. No AI. UTF-8 text. Maximum 8 MiB per input.', &
      'The score is a satirical heuristic, not a fact checker.'
  end subroutine
  subroutine intro()
    integer::i,j
    character(4),parameter::sp='|/-'//achar(92)
    character(20)::bar
    if(quiet.or.json)return
    print '(a)',paint(' +----------------------------------------------+','36'), &
      paint(' | KEVIN SIGMOID SYSTEMS // HYPE-O-METER  1.1.0 |','36'), &
      paint(' +----------------------------------------------+','36'), &
      '   No neural networks were harmed in this audit.'
    if(.not.animate)return
    do i=1,20
      j=mod(i-1,4)+1;bar=repeat('#',i)//repeat('.',20-i)
      write(output_unit,'(a)',advance='no')achar(13)//' ['//sp(j:j)//'] Calibrating moral compass ['//bar//']'
      flush(output_unit);call hype_sleep(24_c_int)
    end do
    write(output_unit,'(a)')achar(13)//' [OK] Moral compass calibrated.                          '
  end subroutine
  subroutine read_input(path,s,status)
    character(*),intent(in)::path
    character(:),allocatable,intent(out)::s
    integer,intent(out)::status
    integer::u,ios,n
    integer(int64)::sz
    status=0
    if(path=='-')then
      allocate(character(max_bytes)::s)
      n=hype_read_stdin(s,int(max_bytes,c_int))
      if(n<0)then
        status=n;return
      end if
      s=s(:n)
    else
      open(newunit=u,file=path,status='old',action='read',access='stream',form='unformatted',iostat=ios)
      if(ios/=0)then
        status=-1;return
      end if
      inquire(unit=u,size=sz,iostat=ios)
      if(ios/=0.or.sz<0)then
        close(u);status=-1;return
      end if
      if(sz>max_bytes)then
        close(u);status=-2;return
      end if
      allocate(character(int(sz))::s)
      if(sz>0)read(u,iostat=ios)s
      close(u)
      if(ios/=0)then
        status=-1;return
      end if
    end if
    if(.not.text_valid(s))status=-3
  end subroutine
  function reason(status) result(s)
    integer,intent(in)::status
    character(:),allocatable::s
    select case(status)
    case(-2);s='input exceeds 8 MiB'
    case(-3);s='not supported UTF-8 plain text (binary or invalid encoding)'
    case default;s='read error'
    end select
  end function
  subroutine sigmoid_graph(r)
    type(report),intent(in)::r
    character(41)::row
    integer::x,y,yy,m
    real(real64)::z
    m=max(1,min(41,nint((max(-6.0_real64,min(6.0_real64,r%z))+6.0_real64)*40.0_real64/12.0_real64)+1))
    print '(a)','  100% |'
    do y=10,0,-1
      row=repeat(' ',41)
      do x=1,41
        z=-6.0_real64+(x-1)*12.0_real64/40.0_real64
        yy=nint(sigmoid(z)*10.0_real64)
        if(x==21)row(x:x)=':'
        if(yy==y)row(x:x)='*'
        if(x==m.and.yy==y)row(x:x)='K'
      end do
      print '(a)','       |'//row
    end do
    print '(a)','    0% +-----------------------------------------', &
      '       -6                  0                   +6', &
      '       Evidence         Neutral               Hype', &
      '       K = your post (horizontal position clamped to +/-6)'
  end subroutine
  subroutine print_report(name,r)
    character(*),intent(in)::name
    type(report),intent(in)::r
    integer::i,j,n,p,k,m
    character(:),allocatable::c,loc
    if(json)then
      write(output_unit,'(a)',advance='no')'{"type":"report","input":'//quote(name)// &
        ',"words":'//istr(r%words)//',"lines":'//istr(r%lines)//',"raw":'//istr(r%raw)// &
        ',"z":'//rstr(r%z)//',"hype_score":'//istr(r%score)//',"publication_value":'//istr(100-r%score)// &
        ',"hype_hits":'//istr(r%hype_hits)//',"evidence_hits":'//istr(r%evidence_hits)// &
        ',"hype_entropy_bits":'//rstr(r%entropy)//',"hype_entropy_normalized":'//rstr(r%entropy_normalized)// &
        ',"hype_hits_per_100_words":'//rstr(r%hype_density)// &
        ',"verdict":'//quote(verdict(r))//',"mode":'//quote(trim(merge('all  ','basic',deep)))//',"findings":['
      n=0
      do i=1,nr
        if(r%f(i)%hits==0)cycle
        if(n>0)write(output_unit,'(a)',advance='no')','
        n=n+1
        write(output_unit,'(a)',advance='no')'{"id":'//quote(trim(rules(i)%id))//',"label":'//quote(trim(rules(i)%label))// &
          ',"hits":'//istr(r%f(i)%hits)//',"weight":'//istr(rules(i)%weight)//',"cap":'//istr(rules(i)%cap)// &
          ',"points":'//istr(points(i,r%f(i)))//',"locations":['
        do j=1,r%f(i)%nloc
          if(j>1)write(output_unit,'(a)',advance='no')','
          write(output_unit,'(a)',advance='no')'{"line":'//istr(r%f(i)%lines(j))//',"hits":'//istr(r%f(i)%occurrences(j))//'}'
        end do
        p=sum(r%f(i)%occurrences(:r%f(i)%nloc))
        write(output_unit,'(a)',advance='no')'],"unlisted_hits":'//istr(r%f(i)%hits-p)//',"terms":['
        m=0
        do k=1,size(rules(i)%terms)
          if(r%f(i)%term_hits(k)==0)cycle
          if(m>0)write(output_unit,'(a)',advance='no')','
          m=m+1
          write(output_unit,'(a)',advance='no')'{"phrase":'//quote(rules(i)%terms(k)%raw)// &
            ',"hits":'//istr(r%f(i)%term_hits(k))//'}'
        end do
        write(output_unit,'(a)',advance='no')']}'
      end do
      print '(a)',']}'
      return
    end if
    print '(a)','', 'INPUT: '//visible(name),'WORDS: '//istr(r%words)//'   LINES: '//istr(r%lines)// &
      '   RULES: '//istr(count(.not.rules%deep.or.deep))//'/'//istr(nr)
    print '(a)','RULE                                 HITS   POINTS   LINES','---------------------------------------------------------------'
    do i=1,nr
      if(r%f(i)%hits==0)cycle
      p=points(i,r%f(i));c='32';if(p>0)c='31'
      loc=''
      do j=1,r%f(i)%nloc
        if(j>1)loc=loc//','
        loc=loc//istr(r%f(i)%lines(j))//'('//istr(r%f(i)%occurrences(j))//')'
      end do
      n=sum(r%f(i)%occurrences(:r%f(i)%nloc))
      if(n<r%f(i)%hits)loc=loc//' ... (+'//istr(r%f(i)%hits-n)//' hits)'
      write(output_unit,'(a32,1x,i7,1x,a8,3x,a)')rules(i)%id,r%f(i)%hits,istr(p),loc
      if(i>=37)print '(a)','    > '//trim(rules(i)%label)//' (weight +'//istr(rules(i)%weight)//', cap '//istr(rules(i)%cap)//')'
      do k=1,size(rules(i)%terms)
        if(r%f(i)%term_hits(k)>0)print '(a)','    > '//rules(i)%terms(k)%raw//' x'//istr(r%f(i)%term_hits(k))
      end do
    end do
    if(r%hype_hits+r%evidence_hits==0)print '(a)','(no matching signals)'
    n=nint(real(r%score,real64)*40.0_real64/100.0_real64)
    c='33';if(r%score>=65)c='31';if(r%score<45)c='32'
    if(animate.and.n>0)then
      do j=1,n,2
        write(output_unit,'(a)',advance='no')achar(13)//' SIGMOID ['//repeat('#',j)//repeat('.',40-j)//']'
        flush(output_unit);call hype_sleep(12_c_int)
      end do
      write(output_unit,'(a)')achar(13)//' SIGMOID ['//repeat('#',n)//repeat('.',40-n)//']'
    end if
    print '(a)','', 'RAW WEIGHTED SUM: '//istr(r%raw)//'   z = '//rstr(r%z), &
      paint('HYPE ['//repeat('#',n)//repeat('.',40-n)//'] '//istr(r%score)//'/100',c), &
      'PUBLICATION VALUE: '//istr(100-r%score)//'/100', &
      'BULLSHIT ENTROPY: '//rstr(r%entropy)//' bits (normalized '//rstr(100*r%entropy_normalized)//'%)', &
      'HYPE DENSITY: '//rstr(r%hype_density)//' hits / 100 words', &
      paint('VERDICT: '//verdict(r),c)
    if(.not.quiet)call sigmoid_graph(r)
    print '(a)','Heuristic only. Matches are not proof, and a URL is not verification.'
  end subroutine
  subroutine print_rules()
    integer::i
    do i=1,nr
      if(json)then
        print '(a)','{"id":'//quote(trim(rules(i)%id))//',"label":'//quote(trim(rules(i)%label))// &
          ',"weight":'//istr(rules(i)%weight)//',"cap":'//istr(rules(i)%cap)// &
          ',"mode":'//quote(trim(merge('all  ','basic',rules(i)%deep)))//',"phrases":'//quote(rules(i)%phrases)//'}'
      else
        write(output_unit,'(a32,1x,i3,1x,a,i0,1x,a,1x,a)')rules(i)%id,rules(i)%weight,'cap=',rules(i)%cap, &
          merge('ALL  ','BASIC',rules(i)%deep),trim(rules(i)%label)
        if(len(rules(i)%phrases)>0)print '(a)','    '//rules(i)%phrases
      end if
    end do
  end subroutine
  subroutine run_report(name,s,status,seen)
    character(*),intent(in)::name,s
    integer,intent(inout)::status,seen
    type(report)::r
    call analyze(s,deep,r);call print_report(name,r);seen=seen+1
    if(threshold>=0.and.r%score>=threshold)status=max(status,1)
  end subroutine
  subroutine scan_directory(path,status,seen)
    character(*),intent(in)::path
    integer,intent(inout)::status,seen
    character(32768)::buf
    character(:),allocatable::p,s
    integer::n,k,rc,scanned,skips,errs,before
    n=hype_scan_begin(path//c_null_char)
    if(n<0)then
      if(n==-2)then
        write(error_unit,'(a)')'Kevin: directory exceeds 10000 files: '//visible(path)
      else
        write(error_unit,'(a)')'Kevin: cannot initialize directory scan: '//visible(path)
      end if
      status=2;return
    end if
    skips=hype_scan_skipped();errs=hype_scan_errors();before=seen
    do k=1,n
      rc=hype_scan_next(buf,int(len(buf),c_int))
      if(rc<=0)then
        errs=errs+1;cycle
      end if
      p=buf(:rc);call read_input(p,s,rc)
      if(rc==0)then
        call run_report(p,s,status,seen)
      else if(rc==-3.or.rc==-2)then
        skips=skips+1
        write(error_unit,'(a)')'Kevin: skipped '//visible(p)//': '//reason(rc)
      else
        errs=errs+1
        write(error_unit,'(a)')'Kevin: '//visible(p)//': '//reason(rc)
      end if
    end do
    scanned=seen-before;call hype_scan_end()
    if(json)then
      print '(a)','{"type":"directory_summary","input":'//quote(path)//',"analyzed":'//istr(scanned)// &
        ',"skipped":'//istr(skips)//',"errors":'//istr(errs)//'}'
    else
      print '(a)','DIRECTORY SUMMARY: '//istr(scanned)//' analyzed, '//istr(skips)//' skipped, '//istr(errs)//' errors.'
    end if
    if(errs>0)status=2
  end subroutine
end module

program hype_o_meter
  use hype_cli
  implicit none
  character(:),allocatable::a,p,s,literal
  integer,allocatable::inputs(:)
  integer::i,n,k,rc,status,seen,io,nt
  logical::endopts,hastext,demo,nocolor,usedstdin,showhelp,showversion
  call init_rules()
  n=command_argument_count();allocate(inputs(n));nt=0
  endopts=.false.;hastext=.false.;demo=.false.;nocolor=.false.;usedstdin=.false.;showhelp=.false.;showversion=.false.
  i=1;literal=''
  do while(i<=n)
    a=arg(i)
    if(endopts)then
      nt=nt+1;inputs(nt)=i;i=i+1;cycle
    end if
    select case(a)
    case('--');endopts=.true.
    case('--all','--deep');deep=.true.
    case('--json');json=.true.
    case('--quiet');quiet=.true.
    case('--no-animation');animate=.false.
    case('--no-color');nocolor=.true.
    case('--rules');rulelist=.true.
    case('--demo');demo=.true.
    case('--help','-h');showhelp=.true.
    case('--version','-v');showversion=.true.
    case('--text')
      if(i==n.or.hastext)call die('--text requires exactly one argument')
      i=i+1;literal=arg(i);hastext=.true.
    case('--fail-on')
      if(i==n)call die('--fail-on requires an integer from 0 to 100')
      i=i+1;a=arg(i)
      if(len(a)==0.or.len(a)>3.or.verify(a,'0123456789')/=0)call die('invalid threshold')
      read(a,*,iostat=io)threshold
      if(io/=0.or.threshold<0.or.threshold>100)call die('invalid threshold')
    case default
      if(len(a)>1)then
        if(a(1:1)=='-')call die('unknown option '//a)
      end if
      nt=nt+1;inputs(nt)=i
    end select
    i=i+1
  end do
  if(showhelp)then
    call help();call finish(0)
  end if
  if(showversion)then
    print '(a)','hype-o-meter 1.1.0';call finish(0)
  end if
  if(rulelist)then
    if(nt>0.or.hastext.or.demo)call die('--rules does not accept input')
    call print_rules();call finish(0)
  end if
  if((hastext.or.demo).and.nt>0)call die('--text and --demo cannot be combined with paths')
  if(hastext.and.demo)call die('--text and --demo are mutually exclusive')
  if(nt==0.and..not.hastext.and..not.demo)then
    if(hype_tty(0_c_int)/=0)then
      call help();call finish(0)
    end if
  end if
  if(json.or.quiet)animate=.false.
  if(hype_tty(1_c_int)==0)animate=.false.
  if(.not.json.and..not.quiet.and..not.nocolor)color=hype_ansi()/=0
  if(.not.color)animate=.false.
  call intro();status=0;seen=0
  if(demo)then
    literal='THRILLED TO ANNOUNCE!!! This revolutionary AI-powered game changer will change everything.'//achar(10)// &
      '100x faster. Guaranteed results. No skills required. Comment INTERESTED!'//achar(10)// &
      'Limited spots. Adapt or die. #AI #Leadership #Innovation'
    call run_report('<demo>',literal,status,seen)
  else if(hastext)then
    if(len(literal)>max_bytes)call die('input exceeds 8 MiB')
    if(.not.text_valid(literal))call die('invalid UTF-8 text')
    call run_report('<text>',literal,status,seen)
  else if(nt==0)then
    call read_input('-',s,rc);if(rc/=0)call die(reason(rc))
    call run_report('<stdin>',s,status,seen)
  else
    do k=1,nt
      p=arg(inputs(k))
      if(p=='-')then
        if(usedstdin)call die('stdin can be read only once')
        usedstdin=.true.;call read_input(p,s,rc)
      else
        rc=hype_kind(p//c_null_char)
        if(rc==2)then
          if(.not.deep)then
            write(error_unit,'(a)')'Kevin: use --all to scan directory '//visible(p);status=2
          else
            call scan_directory(p,status,seen)
          end if
          cycle
        end if
        if(rc/=1)then
          write(error_unit,'(a)')'Kevin: not a regular file: '//visible(p);status=2;cycle
        end if
        call read_input(p,s,rc)
      end if
      if(rc/=0)then
        write(error_unit,'(a)')'Kevin: '//visible(p)//': '//reason(rc);status=2;cycle
      end if
      if(p=='-')p='<stdin>'
      call run_report(p,s,status,seen)
    end do
  end if
  call finish(status)
end program
