/* Prende toda porta TCP (IPv4) do servidor em 127.0.0.1. UDP (o jogo) passa normal.
   clang --target=x86_64-linux-gnu -shared -fPIC -O2 -nostdlib -fuse-ld=lld -o so-local.so so-local.c */
extern void *dlsym(void *, const char *);
extern int getsockopt(int, int, int, void *, unsigned *);
struct in4 { unsigned short fam, port; unsigned addr; unsigned char zero[8]; };
int bind(int s, const void *a, unsigned n) {
    static int (*real)(int, const void *, unsigned);
    if (!real) real = (int (*)(int, const void *, unsigned))dlsym((void *)-1L /* RTLD_NEXT */, "bind");
    int t = 0; unsigned l = sizeof t;
    if (a && n >= sizeof(struct in4) && ((const struct in4 *)a)->fam == 2 /* AF_INET */ &&
        !getsockopt(s, 1 /* SOL_SOCKET */, 3 /* SO_TYPE */, &t, &l) && t == 1 /* SOCK_STREAM */) {
        struct in4 b = *(const struct in4 *)a;
        b.addr = 0x0100007f;
        return real(s, &b, sizeof b);
    }
    return real(s, a, n);
}
