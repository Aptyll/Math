# Attempt 1: yang-mills-in-a-flat-world

Made 2026-12-23 by a fresh Claude agent that saw only the problem text and used no web, code or other files. Saved word for word. "PROVED" is the solver's own label: no human expert has checked it. **This gives away the answers.** The question was tightened a little afterwards.


## What I recognised

- **A, B, C, D:** I already knew the answers and the method (two-dimensional Yang-Mills with the heat-kernel action). The proofs below are written out here, including the geometry of "keep merging".
- **E:** I knew the answer and the Bessel-function route. I worked out a more elementary proof here.
- **F:** I knew the conclusion. The short proof that all separated correlations vanish was worked out here.
- **T1:** I knew the method (split Tr U² into irreducible pieces) and the "-1/2" effect.
- **T2:** I knew the method. The formula, its factorisation, and the proof for loops that touch were worked out here.

## Answers at a glance

| Part | Answer | Sure |
|---|---|---|
| A | $K_s$ and $K_t$ merge to $K_{s+t}$; two unit squares give $K_{2g^2a^2}$ | 99% |
| B | $e^{-3g^2A/8}$ and $e^{-g^2A}$ | 99% |
| C | exactly $0$ | 99% |
| D | $E_j=\tfrac{g^2L}{2}j(j+1)$, gap $\tfrac38g^2L\to\infty$ | 98% |
| E | $\left(I_2(B)/I_1(B)\right)^{A/a^2}\to e^{-3g^2A/8}$ | 99% |
| F | No. On the endless line only the vacuum is left, so the gap is infinite (or: there is nothing to have a gap) | 96% |
| T1 | $\tfrac12(3e^{-g^2A}-1)$; no, it tends to $-\tfrac12$ | 99% |
| T2 | product $\tfrac14e^{-3g^2(A_2-A_1)/8}(1+3e^{-g^2A_1})$; covariance $\tfrac14e^{-3g^2(A_2-A_1)/8}(1+3e^{-g^2A_1}-4e^{-3g^2A_1/4})$; fades like $e^{-3g^2A_2/8}$; not a mass gap | 98% |

## 0. Tools

Write $C_j=j(j+1)$, $D^j$ for the spin-$j$ matrices, $dU$ for Haar measure of total mass 1. With eigenvalues $e^{\pm i\theta}$ of $U$, $\theta\in[0,\pi]$: $\tfrac12\mathrm{Tr}\,U=\cos\theta$, $\chi_j=\sin(d_j\theta)/\sin\theta$, and on class functions $dU=\tfrac2\pi\sin^2\theta\,d\theta$.

**BORROWED (Schur orthogonality).** $\int D^j_{mn}(U)\overline{D^k_{m'n'}(U)}dU=\delta_{jk}\delta_{mm'}\delta_{nn'}/d_j$. A matrix commuting with every $D^j(U)$ is a multiple of $I$.

Call $w$ a *tile weight* if it is a continuous class function with $\int w=1$. Then $w(XY)=w(YX)$. Also $w(U^{-1})=w(U)$, because $U^{-1}$ is conjugate to $U$ in SU(2), so the direction in which we walk round a tile does not matter.

**Step 0.1 (coefficients multiply). PROVED.** Since $w$ is a class function, $\int w(U)D^j(U)dU$ commutes with all $D^j(V)$, so it equals $\hat w_jI$ with $\hat w_j=\tfrac1{d_j}\int w\,\chi_j$, and $\hat w_0=1$. For tile weights $w,w'$, substitute $W=XV$:
$$\int w(XV)\,w'(V^{-1}Y)\,dV=\int w(W)\,w'(W^{-1}XY)\,dW=:(w*w')(XY).$$
Putting $Z=WZ'$, $\int (w*w')(Z)D^j(Z)dZ=\int\!\!\int w(W)w'(Z')D^j(W)D^j(Z')=\hat w_j\hat w'_j\,I$. So $w*w'$ is a tile weight and $\widehat{(w*w')}_j=\hat w_j\hat w'_j$. In the same way
$$\int\chi_j(XV)\,w(V^{-1}Y)\,dV=\hat w_j\,\chi_j(XY).\tag{push}$$
(Put $V=YZ^{-1}$. The left side is $\int\chi_j(XYZ^{-1})w(Z)dZ$, and $\int D^j(Z^{-1})w(Z)dZ=\hat w_jI$ because $w(Z)=w(Z^{-1})$.)

**Step 0.2 (the heat kernel). PROVED.** The series for $K_t$ converges absolutely and uniformly for $t>0$, since $|\chi_j|\le d_j$. By orthogonality $\hat K_{t,j}=e^{-tC_j/2}$, and $\int K_t=1$. That $K_t\ge0$, so that the weights really are probabilities, is proved at the end of part E, which does not depend on anything between here and there.

**Step 0.3 (peeling). PROVED.** Let $S$ be a set of squares in the box. Join two squares not in $S$ if they share an edge that is not an edge of any $S$-square. Suppose every connected component of these remaining squares contains a square with an edge on the box boundary that is not an edge of $S$. Then integrating $\prod_{p\notin S}w(U_p)$ over all edges not belonging to $S$ gives exactly 1, whatever the values on the edges of $S$.

*Proof.* In each component start with that boundary square. Its boundary edge lies in no other square, so integrating it gives $\int w=1$ and the square disappears. List the rest of the component so that each square is joined to an earlier one. When its turn comes, the joining edge lies in no other surviving square, so integrating it gives 1. ∎

With $S$ empty this gives $Z=1$.

**Step 0.4 (discs merge). PROVED, using one BORROWED fact from plane topology:** a simple path (a *chord*) through the inside of a disc, joining two different boundary points, cuts it into two discs, each bounded by the chord and one boundary arc.

Let $C$ be a lattice loop with no crossings, enclosing a disc $D$ of $n$ squares. Integrating $\prod_{p\subset D}w(U_p)$ over the edges strictly inside $D$ gives $w^{*n}(U_C)$.

*Proof.* Induct on $n$. The case $n=1$ is trivial. If $n\ge2$, some edge is interior (otherwise the inside of $D$ would be disconnected). Extend it in a straight line both ways. At an interior vertex all four edges are interior, so we can continue until we first meet $C$ at each end. This is a chord $\gamma$. It cuts $D$ into discs with $n_1+n_2=n$ squares, both smaller. By induction they give $w^{*n_1}(X\gamma)\,w^{*n_2}(\gamma^{-1}Y)$ with $XY=U_C$ up to cyclic order. Integrate one edge of $\gamma$: by 0.1 we get $w^{*n}(XY)$, since the rest of $\gamma$ cancels against its inverse. The other edges of $\gamma$ then integrate to 1. ∎

**Step 0.5 (law of a loop). PROVED, using the BORROWED Jordan curve theorem.** For $C$ as in 0.4 and any continuous class function $f$,
$$\langle f(U_C)\rangle=\int f(U)\,w^{*n}(U)\,dU,\qquad \langle\chi_j(U_C)\rangle=d_j\,\hat w_j^{\,n}.$$
*Proof.* Take $S=D$ in 0.3. A component of outside squares with no boundary edge of the box off $C$ would be a bounded region whose whole edge lies on $C$, that is, a second inside of $C$, which the Jordan curve theorem forbids. So the outside gives 1. The inside gives $w^{*n}(U_C)$ by 0.4. The edges of $C$ are independent Haar and each appears once, so $U_C$ is integrated with Haar measure. ∎

The answer does not depend on the size of the box, so the infinite plane is automatic.

## A. Merging tiles

**PROVED.** Let the squares be $U_p=XV$ and $U_q=V^{-1}Y$, with $V$ the shared edge. By 0.1, averaging over $V$ gives the weight $K_s*K_t$, evaluated at the outer boundary $XY$, with coefficients $e^{-sC_j/2}e^{-tC_j/2}=e^{-(s+t)C_j/2}$. Directly from the series, using $\int\chi_j(XV)\chi_k(V^{-1}Y)dV=\delta_{jk}\chi_j(XY)/d_j$ and absolute convergence:
$$\int K_s(XV)K_t(V^{-1}Y)\,dV=\sum_jd_j^2e^{-(s+t)C_j/2}\frac{\chi_j(XY)}{d_j}=K_{s+t}(XY).$$
For two unit squares the merged tile has weight $K_{2g^2a^2}(U_{\text{outer boundary}})$. The subscript is always $g^2\times$(area).

**Why the limit is easy.** $n$ squares merge into $K_{ng^2a^2}=K_{g^2A}$, a function of the area alone. The spacing has dropped out *exactly*, not just approximately. Cutting a square into four finer ones and averaging over the new edges gives back the old weight. So for any loop that lies on the grids, the numbers are already the continuum numbers at every $a$. For a loop that does not lie on a grid, approximate it by lattice loops whose areas tend to $A$; the answers are continuous in the area.

## B. One loop

**PROVED** from 0.5 with $w=K_{g^2a^2}$ and $n=A/a^2$: $\langle\chi_j(U_C)\rangle=d_j\,e^{-g^2A\,j(j+1)/2}$. Hence
$$\boxed{\langle\tfrac12\mathrm{Tr}\,U_C\rangle=e^{-3g^2A/8}},\qquad\boxed{\langle\tfrac13\chi_1(U_C)\rangle=e^{-g^2A}}.$$
Both obey an area rule. The string tensions $\tfrac38g^2$ and $g^2$ are in the ratio $3:8$ of the $j(j+1)$ values.

## C. Two different squares

**PROVED.** The covariance is exactly $0$. In fact all the squares are independent.

Let $h(x,y)$ and $v(x,y)$ be the horizontal and vertical edges starting at $(x,y)$. The square with lower-left corner $(x,y)$ has
$$U(x,y)=h(x,y)\,v(x+1,y)\,h(x,y+1)^{-1}\,v(x,y)^{-1}.$$
Fix all vertical edges and the bottom row $h(\cdot,0)$. In each column, $h(x,y+1)=v(x,y)^{-1}U(x,y)^{-1}h(x,y)v(x+1,y)$. So we may trade $h(x,1),h(x,2),\dots$ one after another for $U(x,0),U(x,1),\dots$. Each trade is an inversion and multiplications by group elements already fixed, which preserve Haar measure. So before weighting, the $U_p$ are independent Haar variables, independent of the fixed edges. The total weight is $\prod_pK_{g^2a^2}(U_p)$ and $\int K=1$. So after weighting, the $U_p$ are independent, each with density $K_{g^2a^2}$. Therefore
$$\mathrm{Cov}(\tfrac12\mathrm{Tr}\,U_p,\tfrac12\mathrm{Tr}\,U_q)=0\quad(p\neq q),\qquad\langle\tfrac12\mathrm{Tr}\,U_p\rangle=e^{-3g^2a^2/8}.$$
This holds even for neighbours. It uses the free edges: on a closed surface the squares are tied together and the argument fails.

## D. Space is a circle

**PROVED.** Take $N$ sites around the circle, $L=Na$. A state at one time is a function in $L^2(SU(2)^N)$ of the horizontal edges $h_1,\dots,h_N$. One time step $a$ has kernel
$$T(h',h)=\int\prod_{x=1}^Ndv_x\,\prod_{x=1}^NK_{g^2a^2}\!\left(v_x^{-1}h_x\,v_{x+1}\,h_x'^{-1}\right),\qquad v_{N+1}=v_1.$$
Integrate $v_2,\dots,v_N$ with part A. The squares merge into one ring cut along $v=v_1$. With $H=h_1\cdots h_N$ and $H'=h'_1\cdots h'_N$,
$$T(h',h)=\int dv\,K_{Ng^2a^2}(v^{-1}Hv\,H'^{-1}).$$
Now $\int dv\,D^j(v^{-1}Hv)$ commutes with every $D^j$, so it is $\frac{\chi_j(H)}{d_j}I$. Hence
$$T(h',h)=\sum_je^{-Ng^2a^2C_j/2}\,\chi_j(H)\,\chi_j(H')$$
(characters of SU(2) are real). Under Haar measure on the $h_x$, $H$ is Haar, so the functions $\chi_j(H)$ are orthonormal. This formula is therefore the spectral decomposition of $T$: the eigenvalues are $e^{-Ng^2a^2C_j/2}$, once each, and $0$ on everything orthogonal.

Nothing physical is lost in the zero part. A gauge-invariant state is unchanged by $h_x\to g_xh_xg_{x+1}^{-1}$. We can use this to set $h_1=\dots=h_{N-1}=1$, so the state depends only on the conjugacy class of $H$, and the $\chi_j(H)$ are complete for such functions (BORROWED: Peter-Weyl; here it is just completeness of $\sin n\theta$ on $[0,\pi]$).

Set the eigenvalue equal to $e^{-aE_j}$ and use $Na=L$:
$$\boxed{E_j=\frac{g^2L}{2}\,j(j+1),\quad j=0,\tfrac12,1,\dots}\qquad\text{each non-degenerate, exact at every }a.$$
The levels are $0,\ \tfrac38g^2L,\ g^2L,\ \tfrac{15}8g^2L,\dots$ The gap is
$$\boxed{\Delta(L)=E_{1/2}-E_0=\tfrac38\,g^2L\ \longrightarrow\ \infty\quad(L\to\infty).}$$
In words: a state is a loop of electric flux of spin $j$ wrapped round the whole circle. It costs a fixed energy per length, the same $\tfrac12g^2j(j+1)$ as the string tension in B. A longer circle costs more.

## E. The Wilson weight

The normalised weight is $w_B=e^{\frac B2\mathrm{Tr}\,U}/z(B)$, a positive tile weight. Dividing by a constant changes no expectation. By 0.5, exactly, $\langle\tfrac12\mathrm{Tr}\,U_C\rangle=c(B)^{A/a^2}$ with
$$c(B)=\int\tfrac12\mathrm{Tr}\,U\;w_B(U)\,dU=\frac{\int_0^\pi\cos\theta\,\sin^2\theta\,e^{B\cos\theta}d\theta}{\int_0^\pi\sin^2\theta\,e^{B\cos\theta}d\theta}.$$
(In Bessel functions $c(B)=I_2(B)/I_1(B)$. This is not needed below.)

**Step E1: $c(B)=1-\dfrac{3}{2B}+O(B^{-2})$ as $B\to\infty$. PROVED.** Put $s=1-\cos\theta\in[0,2]$. Then $\sin^2\theta\,d\theta=\sqrt{s(2-s)}\,ds$. Write $\langle\cdot\rangle_B$ for the average with density proportional to $\sqrt{s(2-s)}\,e^{-Bs}$. So $c=1-\langle s\rangle_B$.

*Size.* For $k\ge0$ the numerator of $\langle s^k\rangle_B$ is at most $\sqrt2\,\Gamma(k+\tfrac32)B^{-k-3/2}$. For $B\ge1$ the denominator is at least $\int_0^1\sqrt s\,e^{-Bs}ds\ge B^{-3/2}\int_0^1\sqrt u\,e^{-u}du$. So $\langle s^k\rangle_B=O(B^{-k})$.

*Exact relation.* $\int_0^2\frac{d}{ds}\left[(s(2-s))^{3/2}e^{-Bs}\right]ds=0$ says $3\langle1-s\rangle_B=B\langle s(2-s)\rangle_B$. That is,
$$\langle s\rangle_B=\frac{3}{2B}-\frac{3\langle s\rangle_B}{2B}+\frac{\langle s^2\rangle_B}{2}=\frac3{2B}+O(B^{-2}).\ ∎$$

**Step E2. PROVED.** With $B=4/(g^2a^2)$, $\frac3{2B}=\frac38g^2a^2$. So $c(B)=1-\tfrac38g^2a^2+O(a^4)$, and
$$\langle\tfrac12\mathrm{Tr}\,U_C\rangle=\exp\!\left[\tfrac{A}{a^2}\ln c(B)\right]=\exp\!\left[-\tfrac38g^2A+O(a^2)\right]\to\boxed{e^{-3g^2A/8}}.$$
Here $A$ is held fixed while $a\to0$ through spacings whose grids contain the loop (or, more generally, $na^2\to A$).

**Step E3: every spin. PROVED.** $\chi_j$ is a polynomial in $\cos\theta$, so it is a polynomial in $s$. From $\frac{\sin d\theta}{d\sin\theta}=1-\frac{d^2-1}6\theta^2+\dots$, $d_j^2-1=4C_j$ and $s=\theta^2/2+\dots$, we get $\chi_j/d_j=1-\tfrac43C_js+s^2\cdot(\text{polynomial})$. So
$$\hat w_{B,j}=1-\frac{2C_j}{B}+O(B^{-2}),\tag{E3}$$
and with $B=4/(g^2a^2)$, $\hat w_{B,j}^{A/a^2}\to e^{-g^2AC_j/2}$. All of B comes back.

**Step E4: $K_t\ge0$ (owed from 0.2). PROVED.** Take $B_n=4n/t$ and $u_n=w_{B_n}^{*n}$. Then $u_n\ge0$ and $\int u_n=1$. By (E3), $\hat u_{n,j}\to e^{-tC_j/2}=\hat K_{t,j}$. So $\int f u_n\to\int fK_t$ for every finite combination $f$ of characters. These are the polynomials in $\cos\theta$, which are uniformly dense in the continuous class functions (BORROWED: Weierstrass). Since $\int|u_n|=1$ and $\int|K_t|<\infty$, the limit holds for every continuous class function $f$. So $\int fK_t\ge0$ whenever $f\ge0$, and the continuous class function $K_t$ is $\ge0$. ∎

## F. Does this show the prize's gap?

**No.** The gap in the prize should be above zero *and finite*: a lightest particle of some definite mass on infinite space. Here the gap is above zero at finite $L$, but it grows like $\tfrac38g^2L$. On the endless line every excited level has gone to infinity and only the vacuum remains.

**Statement (nothing but the vacuum). PROVED.** Let $R_1,R_2$ be two rectangles of squares with no common vertex, inside the box and away from its boundary. Let $F,G$ be bounded functions of the edges of $R_1$ and of $R_2$. Then $\langle FG\rangle=\langle F\rangle\langle G\rangle$ exactly.

*Proof.* Use 0.3 with $S=R_1\cup R_2$. The squares outside two separated rectangles form one connected set. (Squares left between the rectangles are joined to each other through edges not in $S$, because the rectangles share no vertex.) This set reaches the box boundary, so it integrates to 1 whatever the values on $R_1$ and $R_2$. What remains is a product of an integral over the edges of $R_1$ and one over the edges of $R_2$. ∎

So for a local observable $F$ above a horizontal line and its mirror image $\Theta F$ below it, separated as above, $\langle\overline{\Theta F}\,F\rangle=|\langle F\rangle|^2$. The standard recipe that rebuilds quantum states from correlations (BORROWED: Osterwalder-Schrader reconstruction) uses these numbers as squared lengths of states. So $F-\langle F\rangle$ has length zero, and the space of states made by local observables is one-dimensional: the vacuum alone. The energy spectrum is $\{0\}$. The gap condition "no energy between $0$ and $\Delta$" is then true for *every* $\Delta$. It is true only because the world is empty. This matches $\Delta(L)\to\infty$ in D.

**What is learned.**

- The area rule says that pulling apart two outside charges costs energy $\tfrac38g^2$ per unit length. It is finite and positive here. It describes a string with charges at its ends.
- The gap is the smallest cost of a ripple with no outside charges. Here there are no ripples at all. In one space dimension the field has no sideways direction to wiggle in, and Gauss's law makes the flux constant along the line. The only excitations are flux loops round the whole circle, and they cost energy proportional to $L$.
- So this world has a finite positive string tension without a finite gap. The two statements are different, and one does not hand us the other.
- Units do not forbid a finite gap: $g$ has units of mass here, so a gap such as $2g$ was conceivable. It simply does not occur.
- **GUESS** (widely believed, not shown): in three or four spacetime dimensions, closed flux loops of finite size and finite energy exist, and the lightest one sets a finite positive gap. The merging trick does not reach this. There an edge touches more than two squares, so averaging over it does not return a single tile.

## T1. Walking round twice

**PROVED.** With eigenvalues $e^{\pm i\theta}$: $\mathrm{Tr}\,U^2=2\cos2\theta$ and $\chi_1=1+2\cos2\theta$. So $\mathrm{Tr}\,U^2=\chi_1(U)-1$. By B, $\langle\chi_1(U_C)\rangle=3e^{-g^2A}$. For every $A$:
$$\boxed{\langle\tfrac12\mathrm{Tr}(U_C^2)\rangle=\tfrac12\left(3e^{-g^2A}-1\right).}$$

**Its size does not keep shrinking to zero.** It starts at $1$ for $A=0$, falls through $0$ at $A=\ln3/g^2$, becomes negative, and tends to $-\tfrac12$. The size falls from $1$ to $0$ and then grows back towards $\tfrac12$.

**Why.** Only non-trivial irreducible pieces have an area rule. Going round twice carries two spin-$\tfrac12$ charges together. Two spin halves make spin 1 (the symmetric pair) or spin 0 (the antisymmetric pair), and
$$\mathrm{Tr}\,U^2=\chi_{\rm sym}-\chi_{\rm antisym}=\chi_1-1.$$
The spin-1 part has tension $g^2$ and dies. The spin-0 part is neutral. It has no flux and no tension, so it survives with constant value $-1$, and half of that is $-\tfrac12$. Said another way, a huge loop has $U_C$ spread evenly over SU(2). Evenly spread does not mean the square averages to zero: $\int\tfrac12\mathrm{Tr}\,U^2dU=-\tfrac12$, because Haar measure favours $\theta$ near $\pi/2$, where $U^2$ is near $-1$. This does not break confinement. What obeys an area rule is the *distance from the limit*, $\tfrac32e^{-g^2A}$.

## T2. A loop inside a loop

**Step T2.1 (shrink the outer loop to the inner one). PROVED.** Let $D_1\subset D_2$ be the discs inside $C_1,C_2$, with $n_1<n_2$ squares. The loops may touch or share edges. For any continuous class function $f$ and spin $j$,
$$\langle f(U_{C_1})\chi_j(U_{C_2})\rangle=\hat w_j^{\,n_2-n_1}\,\langle f(U_{C_1})\chi_j(U_{C_1})\rangle.$$

*Proof.* First integrate everything outside $C_2$, which gives 1 as in 0.5. Now induct on $n_2-n_1$. When it is 0 the loops are equal.

*Finding a chord.* If $n_2>n_1$, we claim $D_2$ has a chord $\gamma$ that does not enter the inside of $D_1$ and contains at least one edge of $C_1$.

- *$C_1$ and $C_2$ share at least two vertices.* $C_1\ne C_2$, so $C_1$ has an edge not on $C_2$. Follow $C_1$ from it both ways until first meeting $C_2$. The two ends are different, because there are at least two shared vertices. This stretch of $C_1$ is $\gamma$.
- *They share at most one vertex.* The top row of $C_1$ contains a horizontal edge, so it has at least two vertices. Pick one, $u$, not on $C_2$. In the same way pick $u'$ in the bottom row, not on $C_2$. Go straight up from $u$ until first meeting $C_2$, and straight down from $u'$. These paths avoid $D_1$ and end at different points of $C_2$, one above $C_1$ and one below. Join $u$ to $u'$ along whichever of the two arcs of $C_1$ misses the shared vertex, if there is one. The whole path is $\gamma$.

*Using it.* $\gamma$ cuts $D_2$ into two discs. $D_1$ does not cross $\gamma$, so it lies in one of them, $D'$. The other, $D''$, has $n''\ge1$ squares. Let $\beta$ be the arc of $C_2$ on the edge of $D''$, so $U_{C_2}=X\beta$ and the loop round $D'$ is $U_{C'}=X\gamma$. No edge strictly inside $D''$ or on $\beta$ belongs to $D_1$: the only square of $D_2$ touching such an edge from inside is in $D''$. By 0.4 the inside of $D''$ integrates to $w^{*n''}(\beta^{-1}\gamma)$. Integrate one edge of $\beta$ using (push) for $w^{*n''}$. The result is $\hat w_j^{\,n''}\chi_j(X\gamma)=\hat w_j^{\,n''}\chi_j(U_{C'})$. The other edges of $\beta$ cancel and integrate to 1. We are left with the same problem for $D_1\subset D'$ with fewer squares, and the powers add up to $n_2-n_1$. ∎

**Step T2.2 (the answer). PROVED.** Take $f=\tfrac14\chi_{1/2}$, $j=\tfrac12$, $w=K_{g^2a^2}$, and use $\chi_{1/2}^2=4\cos^2\theta=1+\chi_1$ with $\langle\chi_1(U_{C_1})\rangle=3e^{-g^2A_1}$:
$$\boxed{\langle\tfrac12\mathrm{Tr}\,U_{C_1}\,\tfrac12\mathrm{Tr}\,U_{C_2}\rangle=\tfrac14\,e^{-\frac38g^2(A_2-A_1)}\left(1+3e^{-g^2A_1}\right).}$$
Subtract the product of the averages, $e^{-\frac38g^2(A_1+A_2)}$:
$$\boxed{\mathrm{Cov}=\tfrac14\,e^{-\frac38g^2(A_2-A_1)}\left(1+3e^{-g^2A_1}-4e^{-\frac34g^2A_1}\right).}$$
With $x=e^{-g^2A_1/4}$ the bracket is $1-4x^3+3x^4=(1-x)^2(1+2x+3x^2)$. So the covariance is strictly positive for $A_1>0$. It vanishes as $A_1\to0$, as it should, since $U_{C_1}\to1$.

*Picture.* The ring between the loops carries flux of spin $\tfrac12$. Inside $C_1$ the two fluxes add to spin 0 (free) or spin 1 (tension $g^2$).

**How it fades. PROVED.** For fixed $A_1$ it is a positive constant times $e^{-\frac38g^2A_2}$: exponential in the *area* of the outer loop.

**Is that a mass gap? No.**

1. The outer loop's own average fades at the same rate. The ratio $\mathrm{Cov}/\langle\tfrac12\mathrm{Tr}\,U_{C_2}\rangle=\tfrac14e^{\frac38g^2A_1}(1-x)^2(1+2x+3x^2)$ does not depend on $A_2$ at all. The fading is only the cost of having a big loop. It is string tension.
2. A mass gap is about two *fixed* observables moved a *distance* $r$ apart, with covariance like $e^{-mr}$. Here one observable is being changed, and distance does not appear. $C_2$ can grow a long way off on one side while staying next to $C_1$ on the other. For a square outer loop of side $R$ the fading is $e^{-\frac38g^2R^2}$, which has no fixed rate per unit length.
3. In the test that does measure a gap (loops side by side, sharing no vertex, moved apart) the covariance is exactly $0$ at every distance, by the statement in F. The nested covariance is non-zero only because both loops surround the *same* squares inside $C_1$. That is overlap, not a signal travelling between them.

## What I did not do

- I did not build the continuum theory as a random field in the plane. I showed that the loop averages asked for are independent of $a$ (heat kernel) or converge (Wilson).
- In D, I proved the spectrum for the heat-kernel weight. For the Wilson weight the same steps give $E_j=-\frac{L}{a^2}\ln\hat w_{B,j}$, which tends to the same $E_j$ by (E3).
- The topology facts (Jordan curve theorem, a chord cuts a disc in two) are borrowed.
- No numbers were checked by computer.

## What I would check first if someone doubted me

1. **The factor in the exponent.** $K_t$ has $e^{-tj(j+1)/2}$, so spin $\tfrac12$ gives $\tfrac12\cdot\tfrac34=\tfrac38$. Then check that Wilson agrees independently: $\frac{3}{2B}$ at $B=4/(g^2a^2)$ is also $\tfrac38g^2a^2$. A numerical value of $I_2(B)/I_1(B)$ at $B=100$ should be close to $1-0.015=0.985$.
2. **Limits of T2.** At $A_2=A_1$ the product must be $\langle\cos^2\theta\rangle=\tfrac14(1+3e^{-g^2A_1})$, and it is. At $A_1=0$ it must be $e^{-3g^2A_2/8}$, and it is.
3. **T1 at the ends.** $A=0$ gives $1$; $A=\infty$ gives the Haar average $-\tfrac12$.
4. **The chord step in T2.1** when the loops touch at one vertex or share edges. That is the most delicate bit of geometry here. A small simulation with two nested squares sharing a corner would test it.
5. **The free edges.** C and all the peeling arguments use them. On a torus or a sphere the formulas change.
