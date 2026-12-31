// Malt Farbe und feine Oberfläche eines großen Foto-Scans auf ein kleines Modell.
// Bauen:  clang -O3 -o haut_backen werkzeug/haut_backen.c -lm
// Aufruf: haut_backen gross.bin klein.bin bild.rgb BREITE HOEHE farbe.rgb normal.rgb GROESSE
#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include <string.h>
typedef struct { float x, y, z; } V;
static V sub(V a, V b) { V r = {a.x-b.x, a.y-b.y, a.z-b.z}; return r; }
static V mix3(V a, V b, V c, float u, float v, float w) { V r = {a.x*u+b.x*v+c.x*w, a.y*u+b.y*v+c.y*w, a.z*u+b.z*v+c.z*w}; return r; }
static float dot(V a, V b) { return a.x*b.x+a.y*b.y+a.z*b.z; }
static V norm(V a) { float l = sqrtf(dot(a,a)); if (l < 1e-12f) { V r = {0,1,0}; return r; } V r = {a.x/l, a.y/l, a.z/l}; return r; }
static V cross(V a, V b) { V r = {a.y*b.z-a.z*b.y, a.z*b.x-a.x*b.z, a.x*b.y-a.y*b.x}; return r; }
typedef struct { int nv, ni; V *p, *n; float *uv; float *t; int *i; } Netz;
static Netz lesen(const char *f, int tang) {
	Netz m; FILE *d = fopen(f, "rb"); if (!d) { perror(f); exit(1); }
	fread(&m.nv, 4, 1, d); fread(&m.ni, 4, 1, d);
	m.p = malloc(12L*m.nv); m.n = malloc(12L*m.nv); m.uv = malloc(8L*m.nv); m.i = malloc(4L*m.ni); m.t = tang ? malloc(16L*m.nv) : 0;
	fread(m.p, 12, m.nv, d); fread(m.n, 12, m.nv, d); fread(m.uv, 8, m.nv, d); if (tang) fread(m.t, 16, m.nv, d); fread(m.i, 4, m.ni, d); fclose(d); return m;
}
// Nächster Punkt auf einem Dreieck, als Anteile u v w
static float naechster(V p, V a, V b, V c, float *o) {
	V ab = sub(b,a), ac = sub(c,a), ap = sub(p,a); float d1 = dot(ab,ap), d2 = dot(ac,ap);
	float u, v, w;
	if (d1 <= 0 && d2 <= 0) { u=1; v=0; w=0; goto fertig; }
	V bp = sub(p,b); float d3 = dot(ab,bp), d4 = dot(ac,bp);
	if (d3 >= 0 && d4 <= d3) { u=0; v=1; w=0; goto fertig; }
	float vc = d1*d4 - d3*d2;
	if (vc <= 0 && d1 >= 0 && d3 <= 0) { v = d1/(d1-d3); u = 1-v; w = 0; goto fertig; }
	V cp = sub(p,c); float d5 = dot(ab,cp), d6 = dot(ac,cp);
	if (d6 >= 0 && d5 <= d6) { u=0; v=0; w=1; goto fertig; }
	float vb = d5*d2 - d1*d6;
	if (vb <= 0 && d2 >= 0 && d6 <= 0) { w = d2/(d2-d6); u = 1-w; v = 0; goto fertig; }
	float va = d3*d6 - d5*d4;
	if (va <= 0 && (d4-d3) >= 0 && (d5-d6) >= 0) { w = (d4-d3)/((d4-d3)+(d5-d6)); v = 1-w; u = 0; goto fertig; }
	{ float s = va+vb+vc; if (fabsf(s) < 1e-20f) { u=1; v=w=0; } else { v = vb/s; w = vc/s; u = 1-v-w; } }
fertig:;
	o[0]=u; o[1]=v; o[2]=w; V q = sub(mix3(a,b,c,u,v,w), p); return dot(q,q);
}
#define G 128
static int *kopf, *weiter, *was; static V lo; static float zelle;
static int zl(float a, float l) { int k = (int)((a-l)/zelle); return k < 0 ? 0 : k >= G ? G-1 : k; }
int main(int c, char **a) {
	Netz g = lesen(a[1], 0), k = lesen(a[2], 1); int bw = atoi(a[4]), bh = atoi(a[5]), N = atoi(a[8]);
	unsigned char *bild = malloc(3L*bw*bh); FILE *d = fopen(a[3], "rb"); fread(bild, 3, (long)bw*bh, d); fclose(d);
	V hi = g.p[0]; lo = hi;
	for (int i = 0; i < g.nv; i++) { V p = g.p[i]; lo.x=fminf(lo.x,p.x); lo.y=fminf(lo.y,p.y); lo.z=fminf(lo.z,p.z); hi.x=fmaxf(hi.x,p.x); hi.y=fmaxf(hi.y,p.y); hi.z=fmaxf(hi.z,p.z); }
	zelle = fmaxf(hi.x-lo.x, fmaxf(hi.y-lo.y, hi.z-lo.z)) / G * 1.001f;
	long platz = 0, max = 60000000; kopf = malloc(4L*G*G*G); memset(kopf, 255, 4L*G*G*G); weiter = malloc(4*max); was = malloc(4*max);
	for (int t = 0; t < g.ni/3; t++) {
		V p = g.p[g.i[3*t]], q = g.p[g.i[3*t+1]], r = g.p[g.i[3*t+2]];
		for (int x = zl(fminf(p.x,fminf(q.x,r.x)),lo.x); x <= zl(fmaxf(p.x,fmaxf(q.x,r.x)),lo.x); x++)
		for (int y = zl(fminf(p.y,fminf(q.y,r.y)),lo.y); y <= zl(fmaxf(p.y,fmaxf(q.y,r.y)),lo.y); y++)
		for (int z = zl(fminf(p.z,fminf(q.z,r.z)),lo.z); z <= zl(fmaxf(p.z,fmaxf(q.z,r.z)),lo.z); z++)
			if (platz < max) { int h = (x*G+y)*G+z; was[platz] = t; weiter[platz] = kopf[h]; kopf[h] = (int)platz++; }
	}
	unsigned char *f = calloc(3, (long)N*N), *nn = malloc(3L*N*N), *voll = calloc(1, (long)N*N);
	for (long i = 0; i < (long)N*N; i++) { nn[3*i] = nn[3*i+1] = 128; nn[3*i+2] = 255; }
	for (int t = 0; t < k.ni/3; t++) {
		int *e = k.i + 3*t; float *A = k.uv+2*e[0], *B = k.uv+2*e[1], *C = k.uv+2*e[2];
		float ax=A[0]*N, ay=A[1]*N, bx=B[0]*N, by=B[1]*N, cx=C[0]*N, cy=C[1]*N, fl = (bx-ax)*(cy-ay)-(cx-ax)*(by-ay);
		if (fabsf(fl) < 1e-9f) continue;
		for (int y = (int)fmaxf(0, fminf(ay,fminf(by,cy))-1); y <= fmaxf(ay,fmaxf(by,cy))+1 && y < N; y++)
		for (int x = (int)fmaxf(0, fminf(ax,fminf(bx,cx))-1); x <= fmaxf(ax,fmaxf(bx,cx))+1 && x < N; x++) {
			float px = x+0.5f, py = y+0.5f;
			float v = ((px-ax)*(cy-ay)-(cx-ax)*(py-ay))/fl, w = ((bx-ax)*(py-ay)-(px-ax)*(by-ay))/fl, u = 1-v-w;
			if (u < -0.02f || v < -0.02f || w < -0.02f) continue;
			V p = mix3(k.p[e[0]], k.p[e[1]], k.p[e[2]], u, v, w), n = norm(mix3(k.n[e[0]], k.n[e[1]], k.n[e[2]], u, v, w));
			float best = 1e30f, o[3], bo[3] = {1,0,0}; int bt = -1; int X = zl(p.x,lo.x), Y = zl(p.y,lo.y), Z = zl(p.z,lo.z);
			for (int r = 0; r < 12; r++) {
				for (int i = X-r; i <= X+r; i++) for (int j = Y-r; j <= Y+r; j++) for (int l = Z-r; l <= Z+r; l++) {
					if (i<0||j<0||l<0||i>=G||j>=G||l>=G || (abs(i-X)<r && abs(j-Y)<r && abs(l-Z)<r)) continue;
					for (int s = kopf[(i*G+j)*G+l]; s >= 0; s = weiter[s]) {
						int *h = g.i + 3*was[s]; float q = naechster(p, g.p[h[0]], g.p[h[1]], g.p[h[2]], o);
						V hn = mix3(g.n[h[0]], g.n[h[1]], g.n[h[2]], o[0], o[1], o[2]);
						if (dot(hn, n) < 0) q = q*6 + zelle*zelle*0.02f;      // Rückseiten dünner Teile meiden
						if (q < best) { best = q; bt = was[s]; memcpy(bo, o, 12); }
					}
				}
				if (bt >= 0 && best < r*zelle*r*zelle) break;
			}
			if (bt < 0) continue;
			int *h = g.i + 3*bt; long z = (long)y*N+x;
			float U = 0, W = 0; for (int s = 0; s < 3; s++) { U += g.uv[2*h[s]]*bo[s]; W += g.uv[2*h[s]+1]*bo[s]; }
			U = U*bw-0.5f; W = W*bh-0.5f; int ux = (int)floorf(U), uy = (int)floorf(W); float fx = U-ux, fy = W-uy;
			for (int s = 0; s < 3; s++) { float w4 = 0; for (int q = 0; q < 4; q++) {
				int qx = ux+(q&1), qy = uy+(q>>1); qx = qx<0?0:qx>=bw?bw-1:qx; qy = qy<0?0:qy>=bh?bh-1:qy;
				w4 += bild[3*((long)qy*bw+qx)+s] * ((q&1)?fx:1-fx) * ((q>>1)?fy:1-fy); } f[3*z+s] = (unsigned char)(w4+0.5f); }
			V hn = norm(mix3(g.n[h[0]], g.n[h[1]], g.n[h[2]], bo[0], bo[1], bo[2])); if (dot(hn,n) < 0) hn = n;
			float *ta = k.t+4*e[0]; V T = {ta[0],ta[1],ta[2]}; float ab = dot(T,n); V T2 = {T.x-n.x*ab, T.y-n.y*ab, T.z-n.z*ab}; T = norm(T2);
			V Bt = cross(n, T); float si = ta[3];
			V tn = {dot(hn,T), dot(hn,Bt)*si, dot(hn,n)}; tn = norm(tn);
			nn[3*z] = (unsigned char)(127.5f+127.0f*tn.x); nn[3*z+1] = (unsigned char)(127.5f+127.0f*tn.y); nn[3*z+2] = (unsigned char)(127.5f+127.0f*tn.z);
			voll[z] = 1;
		}
	}
	for (int r = 0; r < 12; r++) {            // Ränder ausweiten, damit keine Nähte sichtbar werden
		unsigned char *v2 = malloc((long)N*N); memcpy(v2, voll, (long)N*N);
		for (int y = 0; y < N; y++) for (int x = 0; x < N; x++) { long z = (long)y*N+x; if (voll[z]) continue; int s[3]={0}, t[3]={0}, m=0;
			for (int j=-1;j<=1;j++) for (int i=-1;i<=1;i++) { int X=x+i,Y=y+j; if (X<0||Y<0||X>=N||Y>=N) continue; long q=(long)Y*N+X; if (!voll[q]) continue; m++; for (int e=0;e<3;e++){s[e]+=f[3*q+e];t[e]+=nn[3*q+e];} }
			if (m) { for (int e=0;e<3;e++){f[3*z+e]=s[e]/m;nn[3*z+e]=t[e]/m;} v2[z]=1; } }
		memcpy(voll, v2, (long)N*N); free(v2);
	}
	d = fopen(a[6], "wb"); fwrite(f, 3, (long)N*N, d); fclose(d); d = fopen(a[7], "wb"); fwrite(nn, 3, (long)N*N, d); fclose(d);
	return 0;
}
