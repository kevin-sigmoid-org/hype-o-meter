/* Only OS plumbing. Scoring and reporting are implemented in Fortran. */
#define _POSIX_C_SOURCE 200809L
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <errno.h>
#ifdef _WIN32
#include <windows.h>
#include <io.h>
#include <fcntl.h>
#define isatty _isatty
#define SEP '\\'
#else
#include <unistd.h>
#include <dirent.h>
#include <time.h>
#define SEP '/'
#endif
#define MAX_FILES 10000
#define MAX_DEPTH 64
static char **paths;
static int count, pos, skipped, errors, truncated;
static int cmp(const void *a,const void *b) { return strcmp(*(char * const *)a,*(char * const *)b); }
static int equal(const char *a,const char *b) { return strcmp(a,b)==0; }
static int excluded(const char *s) {
    return equal(s,".git") || equal(s,".svn") || equal(s,".hg") || equal(s,"node_modules") || equal(s,".venv") || equal(s,"__pycache__");
}
static char *join(const char *a,const char *b) {
    size_t n=strlen(a), m=strlen(b); int slash=n && a[n-1]!=SEP && a[n-1]!='/';
    char *p=malloc(n+m+slash+1); if(!p) return NULL;
    memcpy(p,a,n); if(slash)p[n++]=SEP; memcpy(p+n,b,m+1); return p;
}
static void add(const char *s) {
    if(count==MAX_FILES){truncated=1;return;}
    size_t n=strlen(s); if(n>=32768){++skipped;return;}
    char *p=malloc(n+1); if(!p){++errors;return;} memcpy(p,s,n+1); paths[count++]=p;
}
int hype_kind(const char *p) {
#ifdef _WIN32
    DWORD a=GetFileAttributesA(p);
    if(a==INVALID_FILE_ATTRIBUTES)return -1;
    if(a&FILE_ATTRIBUTE_REPARSE_POINT)return 0;
    return (a&FILE_ATTRIBUTE_DIRECTORY)?2:1;
#else
    struct stat s; if(lstat(p,&s)!=0)return -1;
    if(S_ISREG(s.st_mode))return 1;
    if(S_ISDIR(s.st_mode))return 2;
    return 0;
#endif
}
static void walk(const char *p,int depth) {
    if(depth>MAX_DEPTH){++skipped;return;}
    /* Do not silently truncate the walk based on OS enumeration order.
       If the file limit is exceeded the whole directory scan is rejected. */
    if(truncated)return;
#ifdef _WIN32
    char *mask=join(p,"*"); if(!mask){++errors;return;}
    WIN32_FIND_DATAA e; HANDLE h=FindFirstFileA(mask,&e); free(mask);
    if(h==INVALID_HANDLE_VALUE){if(GetLastError()!=ERROR_FILE_NOT_FOUND)++errors;return;}
    do {
        const char *n=e.cFileName;
        if(equal(n,".")||equal(n,".."))continue;
        if(e.dwFileAttributes&FILE_ATTRIBUTE_REPARSE_POINT){++skipped;continue;}
        if((e.dwFileAttributes&FILE_ATTRIBUTE_DIRECTORY)&&excluded(n)){++skipped;continue;}
        char *q=join(p,n); if(!q){++errors;continue;}
        if(e.dwFileAttributes&FILE_ATTRIBUTE_DIRECTORY)walk(q,depth+1); else add(q);
        free(q);
    } while(!truncated&&FindNextFileA(h,&e));
    if(!truncated&&GetLastError()!=ERROR_NO_MORE_FILES)++errors;
    FindClose(h);
#else
    DIR *d=opendir(p); if(!d){++errors;return;}
    struct dirent *e;
    while(!truncated){
        errno=0; e=readdir(d); if(!e){if(errno)++errors;break;}
        const char *n=e->d_name; if(equal(n,".")||equal(n,".."))continue;
        char *q=join(p,n); if(!q){++errors;continue;}
        int k=hype_kind(q);
        if(k==2){if(excluded(n))++skipped;else walk(q,depth+1);}
        else if(k==1)add(q); else if(k<0)++errors; else ++skipped;
        free(q);
    }
    closedir(d);
#endif
}
void hype_scan_end(void) {
    if(paths){for(int i=0;i<count;i++)free(paths[i]);free(paths);}
    paths=NULL;count=pos=skipped=errors=truncated=0;
}
int hype_scan_begin(const char *p) {
    hype_scan_end(); paths=calloc(MAX_FILES,sizeof(*paths));if(!paths)return -1;
    walk(p,0); if(truncated){hype_scan_end();return -2;}
    qsort(paths,count,sizeof(*paths),cmp);return count;
}
int hype_scan_next(char *out,int cap) {
    if(pos>=count)return 0;
    size_t n=strlen(paths[pos]); if(n>=(size_t)cap){++pos;return -1;}
    memcpy(out,paths[pos++],n+1);return (int)n;
}
int hype_scan_skipped(void){return skipped;}
int hype_scan_errors(void){return errors;}
int hype_tty(int fd){return isatty(fd)?1:0;}
int hype_ansi(void){
    const char *term=getenv("TERM"); if(!isatty(1)|| (term&&equal(term,"dumb")) || getenv("NO_COLOR"))return 0;
#ifdef _WIN32
    HANDLE h=GetStdHandle(STD_OUTPUT_HANDLE); DWORD mode;
    if(!GetConsoleMode(h,&mode))return 0;
    if(!SetConsoleMode(h,mode|ENABLE_VIRTUAL_TERMINAL_PROCESSING))return 0;
#endif
    return 1;
}
void hype_sleep(int ms){
#ifdef _WIN32
    Sleep((DWORD)ms);
#else
    struct timespec t={ms/1000,(ms%1000)*1000000L}; while(nanosleep(&t,&t)==-1&&errno==EINTR){}
#endif
}

/* Reading stdin through C keeps redirected input byte-exact and bounded. */
int hype_read_stdin(char *out,int cap){
#ifdef _WIN32
    if(_setmode(_fileno(stdin),_O_BINARY)==-1)return -1;
#endif
    size_t n=fread(out,1,(size_t)cap,stdin);
    if(ferror(stdin))return -1;
    if(n==(size_t)cap){int c=fgetc(stdin);if(c!=EOF)return -2;if(ferror(stdin))return -1;}
    return (int)n;
}
