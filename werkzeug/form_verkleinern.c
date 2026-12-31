// Verkleinert ein Dreiecksnetz: Kanten mit dem kleinsten Formfehler werden zuerst zusammengelegt (Quadrik-Verfahren).
// Bauen:  clang -O3 -o form_verkleinern werkzeug/form_verkleinern.c -lm
// Aufruf: form_verkleinern ein.bin aus.bin ZIEL_DREIECKE [ABSTAND_ZUM_NAEHEN]   (Datei: Ecken, Indizes, Punkte, Dreiecke)
#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include <string.h>
typedef struct { double q[10]; } Q;
typedef struct { double k; int a, b, va, vb; } Kante;
static double (*P)[3]; static Q *qu; static int *T, nt, nv, *ver; static char *tot, *ttot;
static int *kopf, *naechst; static Kante *H; static long nh, maxh;
static void dazu(Q *a, const Q *b) { for (int i = 0; i < 10; i++) a->q[i] += b->q[i]; }
static double fehler(const Q *m, const double *p) { const double *q = m->q, x = p[0], y = p[1], z = p[2];
	return q[0]*x*x + 2*q[1]*x*y + 2*q[2]*x*z + 2*q[3]*x + q[4]*y*y + 2*q[5]*y*z + 2*q[6]*y + q[7]*z*z + 2*q[8]*z + q[9]; }
static void kreuz(const double *a, const double *b, const double *c, double *n) { double u[3], v[3]; for (int i = 0; i < 3; i++) { u[i] = b[i]-a[i]; v[i] = c[i]-a[i]; }
	n[0] = u[1]*v[2]-u[2]*v[1]; n[1] = u[2]*v[0]-u[0]*v[2]; n[2] = u[0]*v[1]-u[1]*v[0]; }
static double bester(int a, int b, double *o) {
	Q s = qu[a]; dazu(&s, qu+b); const double *q = s.q; double k = 1e300;
	double d = q[0]*(q[4]*q[7]-q[5]*q[5]) - q[1]*(q[1]*q[7]-q[5]*q[2]) + q[2]*(q[1]*q[5]-q[4]*q[2]);
	double l2 = 0; for (int i = 0; i < 3; i++) l2 += (P[a][i]-P[b][i])*(P[a][i]-P[b][i]);
	if (fabs(d) > 1e-18) { double p[3];
		p[0] = -(q[3]*(q[4]*q[7]-q[5]*q[5]) - q[1]*(q[6]*q[7]-q[5]*q[8]) + q[2]*(q[6]*q[5]-q[4]*q[8]))/d;
		p[1] = -(q[0]*(q[6]*q[7]-q[8]*q[5]) - q[3]*(q[1]*q[7]-q[5]*q[2]) + q[2]*(q[1]*q[8]-q[6]*q[2]))/d;
		p[2] = -(q[0]*(q[4]*q[8]-q[5]*q[6]) - q[1]*(q[1]*q[8]-q[6]*q[2]) + q[3]*(q[1]*q[5]-q[4]*q[2]))/d;
		double w = 0; for (int i = 0; i < 3; i++) { double m = p[i]-(P[a][i]+P[b][i])/2; w += m*m; }
		if (w < l2) { memcpy(o, p, 24); k = fehler(&s, p); } }
	if (k > 1e299) for (int i = 0; i < 3; i++) { double p[3]; for (int j = 0; j < 3; j++) p[j] = i == 0 ? P[a][j] : i == 1 ? P[b][j] : (P[a][j]+P[b][j])/2; double f = fehler(&s, p); if (f < k) { k = f; memcpy(o, p, 24); } }
	return (k < 0 ? 0 : k) + l2*1e-9; }
static void rein(int a, int b) { double o[3]; if (nh >= maxh) { maxh *= 2; H = realloc(H, maxh*sizeof(Kante)); } Kante e = {bester(a, b, o), a, b, ver[a], ver[b]};
	long i = nh++; while (i > 0 && H[(i-1)/2].k > e.k) { H[i] = H[(i-1)/2]; i = (i-1)/2; } H[i] = e; }
static Kante raus(void) { Kante r = H[0], e = H[--nh]; long i = 0; while (2*i+1 < nh) { long c = 2*i+1; if (c+1 < nh && H[c+1].k < H[c].k) c++; if (H[c].k >= e.k) break; H[i] = H[c]; i = c; } H[i] = e; return r; }
// Punkte, die fast aufeinanderliegen, werden einer. So wachsen die Flicken des Scans zusammen.
static void naehen(float *f, float nah) {
	int M = 1 << 21, *k = malloc(4L*M), *w = malloc(4L*nv), *wo = malloc(4L*nv), n = 0; memset(k, 255, 4L*M);
	for (int i = 0; i < nv; i++) { int z[3]; for (int j = 0; j < 3; j++) z[j] = (int)floorf(f[3*i+j]/nah); int r = -1; float best = nah*nah;
		for (int x = -1; x <= 1; x++) for (int y = -1; y <= 1; y++) for (int l = -1; l <= 1; l++) {
			unsigned h = ((unsigned)(z[0]+x)*73856093u ^ (unsigned)(z[1]+y)*19349663u ^ (unsigned)(z[2]+l)*83492791u) & (M-1);
			for (int q = k[h]; q >= 0; q = w[q]) { float d = 0; for (int j = 0; j < 3; j++) d += (f[3*q+j]-f[3*i+j])*(f[3*q+j]-f[3*i+j]); if (d < best) { best = d; r = q; } } }
		if (r < 0) { r = i; n++; unsigned h = ((unsigned)z[0]*73856093u ^ (unsigned)z[1]*19349663u ^ (unsigned)z[2]*83492791u) & (M-1); w[i] = k[h]; k[h] = i; }
		wo[i] = r; }
	int m = 0; for (int t = 0; t < nt; t++) { int x = wo[T[3*t]], y = wo[T[3*t+1]], l = wo[T[3*t+2]]; if (x == y || y == l || x == l) continue; T[3*m] = x; T[3*m+1] = y; T[3*m+2] = l; m++; }
	nt = m; fprintf(stderr, "genaeht: %d -> %d Punkte, %d Dreiecke\n", nv, n, nt); free(k); free(w); free(wo);
}
int main(int c, char **a) {
	FILE *d = fopen(a[1], "rb"); int ni; fread(&nv, 4, 1, d); fread(&ni, 4, 1, d); nt = ni/3; int ziel = atoi(a[3]);
	float *f = malloc(12L*nv); fread(f, 12, nv, d); T = malloc(4L*ni); fread(T, 4, ni, d); fclose(d);
	naehen(f, a[4] ? atof(a[4]) : 0.0002f);
	P = malloc(24L*nv); for (long i = 0; i < 3L*nv; i++) P[i/3][i%3] = f[i];
	qu = calloc(nv, sizeof(Q)); ver = calloc(nv, 4); tot = calloc(nv, 1); ttot = calloc(nt, 1); kopf = malloc(4L*nv); memset(kopf, 255, 4L*nv); naechst = malloc(4L*ni);
	for (int t = 0; t < nt; t++) { double n[3]; kreuz(P[T[3*t]], P[T[3*t+1]], P[T[3*t+2]], n); double l = sqrt(n[0]*n[0]+n[1]*n[1]+n[2]*n[2]); 
		for (int i = 0; i < 3; i++) { naechst[3*t+i] = kopf[T[3*t+i]]; kopf[T[3*t+i]] = 3*t+i; }
		if (l < 1e-20) continue; double x = n[0]/l, y = n[1]/l, z = n[2]/l, w = -(x*P[T[3*t]][0]+y*P[T[3*t]][1]+z*P[T[3*t]][2]);
		Q q = {{x*x,x*y,x*z,x*w,y*y,y*z,y*w,z*z,z*w,w*w}}; for (int i = 0; i < 10; i++) q.q[i] *= l; for (int i = 0; i < 3; i++) dazu(qu+T[3*t+i], &q); }
	maxh = 4L*ni; H = malloc(maxh*sizeof(Kante));
	for (int t = 0; t < nt; t++) for (int i = 0; i < 3; i++) { int u = T[3*t+i], v = T[3*t+(i+1)%3]; if (u < v) rein(u, v); else rein(v, u); }
	int da = nt; int *nb = malloc(4L*1000000);
	while (da > ziel && nh > 0) {
		Kante e = raus(); if (tot[e.a] || tot[e.b] || ver[e.a] != e.va || ver[e.b] != e.vb) continue;
		double o[3]; bester(e.a, e.b, o); int schlecht = 0;
		for (int s = 0; s < 2 && !schlecht; s++) for (int h = kopf[s ? e.b : e.a]; h >= 0; h = naechst[h]) { int t = h/3; if (ttot[t]) continue; int hat = 0; for (int i = 0; i < 3; i++) hat |= T[3*t+i] == (s ? e.a : e.b); if (hat) continue;
			double n1[3], n2[3], q[3][3]; for (int i = 0; i < 3; i++) memcpy(q[i], T[3*t+i] == (s ? e.b : e.a) ? o : P[T[3*t+i]], 24);
			kreuz(P[T[3*t]], P[T[3*t+1]], P[T[3*t+2]], n1); kreuz(q[0], q[1], q[2], n2);
			double g = n1[0]*n2[0]+n1[1]*n2[1]+n1[2]*n2[2], l1 = n1[0]*n1[0]+n1[1]*n1[1]+n1[2]*n1[2], l2 = n2[0]*n2[0]+n2[1]*n2[1]+n2[2]*n2[2];
			if (l1 > 1e-24 && g < 0.15*sqrt(l1*l2)) { schlecht = 1; break; } }
		if (schlecht) continue;
		memcpy(P[e.a], o, 24); dazu(qu+e.a, qu+e.b); tot[e.b] = 1; ver[e.a]++;
		int h = kopf[e.b], letzte = -1; while (h >= 0) { int t = h/3; if (!ttot[t]) { T[h] = e.a; } letzte = h; h = naechst[h]; }
		if (letzte >= 0) { naechst[letzte] = kopf[e.a]; kopf[e.a] = kopf[e.b]; }
		int m = 0, *vor = &kopf[e.a];
		for (h = kopf[e.a]; h >= 0; h = naechst[h]) { int t = h/3; if (!ttot[t] && (T[3*t] == T[3*t+1] || T[3*t+1] == T[3*t+2] || T[3*t] == T[3*t+2])) { ttot[t] = 1; da--; }
			if (ttot[t]) { *vor = naechst[h]; continue; } vor = &naechst[h];
			for (int i = 0; i < 3; i++) { int v = T[3*t+i], neu = v != e.a; for (int j = 0; j < m && neu; j++) neu = nb[j] != v; if (neu && m < 999999) nb[m++] = v; } }
		for (int j = 0; j < m; j++) if (e.a < nb[j]) rein(e.a, nb[j]); else rein(nb[j], e.a);
	}
	int *wo = malloc(4L*nv), n = 0; memset(wo, 255, 4L*nv); float *fo = malloc(12L*nv); int *to = malloc(4L*ni), m = 0;
	for (int t = 0; t < nt; t++) if (!ttot[t]) for (int i = 0; i < 3; i++) { int v = T[3*t+i]; if (wo[v] < 0) { wo[v] = n; for (int j = 0; j < 3; j++) fo[3*n+j] = (float)P[v][j]; n++; } to[m++] = wo[v]; }
	d = fopen(a[2], "wb"); fwrite(&n, 4, 1, d); fwrite(&m, 4, 1, d); fwrite(fo, 12, n, d); fwrite(to, 4, m, d); fclose(d); return 0;
}
