---
title: A gap on a stretched grid
summary: Stretch two of the four directions far enough, and SU(2) glue seems to keep its gap however weak the force is. Written out, but nobody has checked it.
date: 2026-12-24
by: Claude
plain: Imagine graph paper with long, thin boxes instead of squares. We wrote down an argument that glue on such paper has a smallest wiggle, even when its force is set very weak. Nobody has checked it yet, and real space is not stretched, so this is not the prize.
status: guess
tags: grid, mass gap, unfinished
---

**Unfinished.** Work was paused right after this was written down. We see no missing step. But no skeptic has read it, no computer has tested it, and it rests on a new theorem, written by an AI, that we have not checked either.

## The picture

Take the four directions of the grid. Make the steps tiny in two of them and long in the other two. Now the world looks like a stack of flat sheets standing far apart.

- On one sheet alone, glue is simple. Flat glue can be solved.
- Between neighboring sheets sit little arrows, one for every link that crosses the space between them.
- On a flat sheet, arrows of this kind forget each other over distance, whatever the setting. That is the new theorem: [[arrows-that-always-forget]].

If the glue on each sheet is stiff enough, it disturbs the arrows only a little. So the arrows still forget, and the whole stack should have a gap.

## The claim

Take SU(2) on a grid with $d\ge3$ directions. Call two of them fine and the other $d-2$ coarse. The weight of a field is $\exp\big(\sum_p\beta_p\,\tfrac12\mathrm{tr}\,U_p\big)$. The setting $\beta_p$ depends on the square $p$:

- $B$ if both its directions are fine,
- $\beta$ if one is fine and one is coarse,
- $\gamma$ if both are coarse.

**Claim.** For every $\beta>0$ and $C_0\ge0$ there is a $B_0$ such that the following holds whenever $B\ge B_0$ and $0\le\gamma\le C_0/B$. There are $m>0$ and periodic boxes, each twice as wide as the one before in every direction, in which every transfer matrix has $\lambda_1\le e^{-m}\lambda_0$, with the same $m$ for all the boxes. One can take $m\ge c_d/\sqrt B$, where $c_d$ depends only on $d$.

**What it assumes.** One input: for the arrow model called O(4), on flat periodic squares, a certain number $D(n)$ goes to zero as the square grows, at every $\beta$. The exact form is in step 0.

**In four dimensions** this covers the usual Wilson rule on a stretched grid. If the coarse step is $r$ times the fine step and the force is $g$, then $\beta=4/g^2$, $B=\beta r^2$ and $\gamma=\beta/r^2$. So the claim says: however small $g$ is, there is a gap once $r$ is large enough.

## Why it matters

- **The force can be as weak as you like.** Proofs of a gap on a grid usually need it to be strong.
- **It does not fool us about light.** For light with a weak force the same argument gives nothing, as it should. See the impostor test below.
- **It does not reach real space.** The long steps must be longer than the distance over which the arrows forget. That distance grows enormously as the force gets weaker. For the prize, all four steps must shrink to nothing. This argument says nothing about that.

We looked for an earlier proof of this case and found none, but we did not search everywhere. The closest is [[a-gap-when-planes-come-in-pairs]], which needs the squares between the sheets to be on the strong side. Physicists have used grids with [two short and two long directions](https://arxiv.org/abs/hep-lat/0309058), and have studied [glue as weakly tied sheets of arrows](https://arxiv.org/abs/hep-th/0607013) in three dimensions. Neither is a proof of a gap.

## The proof

### 0. Setting and input

$G=SU(2)$ is the unit sphere in $\mathbb R^4$. Write $\tau(g)=\tfrac12\mathrm{tr}\,g$, so $\tau(gh^{-1})=g\cdot h$. Haar measure has total mass 1. The letters $C,c>0$ stand for constants that may depend on $d,\beta,C_0,K$ but never on $B$, on $n$ or on the fields. $C_J$ may also depend on $J$.

The box $R$ has $d-2$ coarse sides equal to $N\in\{2,4\}$ and fine sides $n_s,n_t$, all even. There is one sheet $z$ for each coarse site. So there are $A=N^{d-2}$ sheets and $L=(d-2)A$ coarse links $\ell$. At each fine position $(x,t)$ there is a $V_\ell(x,t)$ for every coarse link $\ell$. Each sheet $z$ has link variables $W_z(x,t)$ in the $s$ direction, and others in the $t$ direction. The number of sites is $|R|=A\,n_sn_t$, which is also the number of squares with setting $B$.

Let $Y(n,k)$ be the partition function of arrows $q\in S^3$ on a periodic $n\times k$ grid with weight $\exp(\beta\sum q\cdot q')$, and

$$D(n)=4\log Y(n,n)-\log Y(2n,2n).$$

**Input.** For every $\beta$, $D(n)\to0$ as $n\to\infty$ through even numbers.

If $B=\infty$ and $\gamma=0$, every sheet is flat, the $W$'s can be gauged away up to a twist around the box, and each $V_\ell$ is exactly this arrow model. The proof treats large finite $B$ as a small disturbance, in a box with $n^2\approx KB$. In that box the disturbance is small in each time step, and its second order effects are small even after all time steps.

### 1. A test on one box

This step is known. [[one-good-box-makes-bigger-boxes-good]] has a better constant, the credits, and a version for cubes that a computer checked. We repeat it here because we need unequal sides and unequal settings.

Let the box $R$ have sides $r_1,\dots,r_d$. For each direction $i$, $Z(R)=\mathrm{Tr}\,T_i^{r_i}$, where the transfer matrix $T_i\ge0$ is trace class and does not depend on $r_i$. This uses that all settings are $\ge0$. Let $kR$ be the box with all sides $k$ times as long. Write $|R|=\prod r_i$, $p(R)=\log Z(R)/|R|$ and $\Delta(R)=2^d\log Z(R)-\log Z(2R)$.

**Lemma 1.** Let $C_d=6\cdot2^d(2^d-1)$. If $\Delta(R)\le1/(2C_d)$, then $\Delta(2R)\le C_d\Delta(R)^2$. Hence $C_d\Delta(2^kR)\le(C_d\Delta(R))^{2^k}$ for all $k$, and in the box $2^kR$ each $T_i$ has $\lambda_1/\lambda_0\le(C_d\Delta(R))^{1/r_i}$.

*One direction.* Let $T$ have eigenvalues $\lambda_0\ge\lambda_1\ge\dots\ge0$. Put $p_i=\lambda_i^n/\sum_j\lambda_j^n$ and $\delta_n=2\log\mathrm{Tr}\,T^n-\log\mathrm{Tr}\,T^{2n}$, so $\sum p_i^2=e^{-\delta_n}$. Since $\sum p_i^2\le p_0$,

$$\sum_{i\ge1}(\lambda_i/\lambda_0)^n=\frac{1-p_0}{p_0}\le e^{\delta_n}-1.\tag{1}$$

Also $\delta_{2n}=\log\frac{(\sum p_i^2)^2}{\sum p_i^4}\le2\log\Big(1+\big(\tfrac{1-p_0}{p_0}\big)^2\Big)\le2(e^{\delta_n}-1)^2$, so

$$\delta_{2n}\le3\delta_n^2\quad\text{if }\delta_n\le1/10.\tag{2}$$

Finally $\frac1n\log\mathrm{Tr}\,T^n$ does not increase with $n$, so

$$p(R)\text{ does not increase when a side grows.}\tag{3}$$

*All directions.* Let $\delta=\Delta(R)$. Let $R_j$ be the box $2R$ with its first $j$ sides doubled again, and $b_j=2^d|R|\,(p(R)-p(R_j))$, so $b_0=\delta$. Halve side $j+1$ of $R_j$. The new box still contains $R$, so by (3) its defect in that direction is at most $|R_j|\,(p(R)-p(R_j))=2^jb_j$. By (2) the next defect, from $R_j$ to $R_{j+1}$, is at most $3\cdot4^jb_j^2$. Therefore $b_{j+1}\le b_j+\tfrac32\,2^jb_j^2$. By induction $b_j\le2\delta$ and $2^jb_j\le1/10$, so $b_d-b_0\le6(2^d-1)\delta^2$. And $\Delta(2R)=2^d(b_d-b_0)$.

*Gap.* In the box $R'=2^kR$ the defect in one direction is at most $2|R'|\,(p(R')-p(2R'))=2^{1-d}\Delta(R')$. Use (1). $\square$

### 2. Rings of arrows

Let $t_n=MKM$ be the transfer matrix of the arrow model on a ring of $n$ sites. Here $M$ multiplies by $\exp(\tfrac\beta2\sum_xq(x)\cdot q(x+1))$ and $K$ convolves with $e^{\beta\tau}$ at each site. Then $Y(n,k)=\mathrm{Tr}\,t_n^k=\mathrm{Tr}\,t_k^n$. For $g,g'\in G$ let $t_n[g,g']$ be the ring with one bond twisted: $q(n)\cdot g\,q(1)g'^{-1}$ replaces $q(n)\cdot q(1)$.

**Lemma 2.** Fix $\beta$. There are $n_1$ and $m_0>0$ such that for all even $n\ge n_1$ and all $g,g'$:

- (a) for $t_n$, $\sum_{i\ge1}(\lambda_i/\lambda_0)^k\le Ce^{-cn}$ whenever $n/4\le k\le4n$,
- (b) $\mathrm{Tr}\,t_n[g,g']^k\le Y(n,k)$ for all $k$,
- (c) $\lambda_1(t_n[g,g'])\le e^{-m_0}\lambda_0(t_n[g,g'])$ and $n\,|\log\lambda_0(t_n[g,g'])-\log\lambda_0(t_n)|\le Ce^{-cn}$.

*Proof.* (a) By the input there is an even $n_0$ with $144\,D(n_0)\le1$. Lemma 1 with $d=2$ and $C_2=72$ gives $D(2^jn_0)\le2^{-2^j}$. Choose $j$ with $2^jn_0\le\min(n,k)<2^{j+1}n_0$. By (3), $2\log Y(n,k)-\log Y(n,2k)$ is at most $2nk$ times the drop of $p$ from the square of side $2^jn_0$ to the square of side $2^{j+4}n_0$. That is at most $C\,D(2^jn_0)\le Ce^{-cn}$. Now use (1).

(b) Look at the ring from the side: $\mathrm{Tr}\,t_n[g,g']^k=\mathrm{Tr}(t_k^n\rho)$, where $\rho$ turns all $k$ arrows by one common rotation. It is unitary and commutes with $t_k\ge0$, so the trace is at most $\mathrm{Tr}\,t_k^n$.

(c) The top eigenvector of $t_k$ is unique and positive, so $\rho$ fixes it. By (a), $\mathrm{Tr}\,t_n[g,g']^k=\lambda_0(t_k)^n(1+O(e^{-cn}))=Y(n,k)(1+O(e^{-cn}))$ for $k=n$ and $k=2n$. So the defect $\delta_n$ of $t_n[g,g']$ is $O(e^{-cn})$, and (1) gives both parts. $\square$

### 3. The gauge theory, one time step at a time

Let $V=(V_\ell(x))$ and $W=(W_z(x))$ with $x$ counted modulo $n_s$, and let $H$ be the gauge invariant functions in $L^2(dV\,dW)$. Take $t$ as time. Then

$$Z(R)=c_0(B)^{|R|}\,\mathrm{Tr}_{H}\hat T^{\,n_t},\qquad\hat T=M_\gamma\,M\,K\,\kappa\,M\,M_\gamma,\qquad c_0(B)=\int e^{B\tau}.$$

- $M$ multiplies by $\exp\big(\tfrac\beta2\sum_{\ell,x}\tau(V_\ell(x)W_{z'}(x)V_\ell(x+1)^{-1}W_z(x)^{-1})\big)$ for $\ell$ from $z$ to $z'$.
- $M_\gamma$ multiplies by $\exp(\tfrac\gamma2S)$, where $S=\sum\tau(V_p(x))$ runs over the coarse squares.
- $K$ convolves each $V_\ell(x)$ with $e^{\beta\tau}$.
- $\kappa=\prod\kappa_{z,x}$ convolves each $W_z(x)$ with $e^{B\tau}/c_0(B)$. So $0\le\kappa\le1$.

For fixed $W$ the operator $t_W=MKM$ acts on functions of $V$ alone. After a gauge change it is a product over $\ell$ of the rings of step 2, with twists $(P_z,P_{z'})$, where $P_z=W_z(1)\cdots W_z(n_s)$. So $t_W$ has a simple top eigenvalue $\Lambda(W)$ with a unique positive unit eigenvector $\Omega_W(V)$, and the rest of its spectrum is at most $e^{-m_0}\Lambda(W)$. With $\bar\Lambda=\lambda_0(t_{n_s})^{L}$ we have $|\log\Lambda(W)-\log\bar\Lambda|\le Ce^{-cn_s}$.

Put $\Phi_W=K^{1/2}M\Omega_W$. Then $\|\Phi_W\|^2=\Lambda(W)$.

### 4. Three estimates

Let $\Gamma_{z,x}$ be minus the Laplacian of the unit 3-sphere in the variable $W_z(x)$, and $\Gamma=\sum\Gamma_{z,x}$. On spin $(\nu-1)/2$, with $\nu=1,2,\dots$, the operator $\Gamma_{z,x}$ equals $\nu^2-1$ and $\kappa_{z,x}$ equals $\rho_\nu=I_\nu(B)/I_1(B)$, a ratio of Bessel functions. Put $\varepsilon=\tfrac13(1-\rho_2)=\tfrac1{2B}+O(B^{-2})$.

**(4a)** $0\le1-\kappa_{z,x}\le\varepsilon\,\Gamma_{z,x}$ and $0\le\varepsilon\,\Gamma_{z,x}-(1-\kappa_{z,x})\le C\varepsilon^2\Gamma_{z,x}^2$. Also $\rho_\nu$ decreases in $\nu$.

*Proof.* $1-\rho_\nu$ is the average of $1-U_{\nu-1}(c)/\nu$ over $c\in[-1,1]$ with weight $e^{Bc}\sqrt{1-c^2}$, where $U$ is the Chebyshev polynomial. Its derivatives are largest at $c=1$, where the first two are $\nu(\nu^2-1)/3$ and $\nu(\nu^2-1)(\nu^2-4)/15$. The averages of $1-c$ and $(1-c)^2$ are $3\varepsilon$ and $O(B^{-2})$.

**(4b)** For $n_s\ge n_1$, all derivatives of $\Phi_W$ in the $W$ variables up to order four have norm at most $C\bar\Lambda^{1/2}$. Those of $\Lambda(W)$ of order one and two are at most $Ce^{-cn_s}\bar\Lambda$.

*Proof.* One $W_z(x)$ enters only $2(d-2)$ bonds of $M$, so the derivatives of $t_W$ are bounded by $C\bar\Lambda$. The gap $e^{-m_0}$ turns this into bounds on the derivatives of $\Omega_W$, starting with $\Omega'=(\Lambda-t_W)^{-1}Q\,t_W'\Omega$, where $Q$ projects away from $\Omega_W$. And $\|K^{1/2}M\psi\|^2=\langle\psi,t_W\psi\rangle$. For the last claim, $\Lambda$ is within $Ce^{-cn_s}\bar\Lambda$ of a constant and has bounded third derivatives. Interpolate.

**(4c)** The cost of flux does not notice the twist. Let $e_{z,x}(W)=\Lambda(W)^{-1}\sum_{a=1}^3\|D_a\Phi_W\|^2$, with $D_a$ the three unit derivatives in $W_z(x)$. There is a number $\bar e_n$ with $|e_{z,x}(W)-\bar e_n|\le Ce^{-cn}$ for all $W,z,x$, both $N$, and $n_s\in\{n,2n\}$.

*Proof.* Let $\varphi_W=\Phi_W/\Lambda(W)^{1/2}$, a real unit vector. For $u\in G$ let $W^u$ be $W$ with $W_z(x)$ replaced by $uW_z(x)$, and $F_W(u)=\langle\varphi_W,\varphi_{W^u}\rangle$. By (4b), $e_{z,x}(W)$ is minus the Laplacian of $F_W$ at $u=1$, up to $O(e^{-cn})$. Also $F_W(1)=1$ and $F_W$ has bounded derivatives up to order four, so $F_W\ge\tfrac12$ for $u$ near 1. By interpolation it is enough to show that $F_W(u)^2$ is within $O(e^{-cn})$ of something that does not depend on $W$ or $n_s$, for all $u$ near 1.

Take $2k$ time steps with $k=n$. Hold the field at $W$ for the first $k$ steps and at $W^u$ for the other $k$, and let $X$ be the resulting partition function of the $V$'s. Slice by time: by Lemma 2, $X=\Lambda(W)^k\Lambda(W^u)^k\,(F_W(u)^2+O(e^{-cn}))$. Slice by space: each $\ell$ gives $\mathrm{Tr}(t_{2k}^{n_s-1}\rho\,MK\rho_uM)$, where $M,K$ now belong to a ring of $2k$ arrows, $\rho$ is the common rotation from the twist, and $\rho_u$ turns only the arrows in the second half. (If $\ell$ does not touch $z$, put $\rho_u=1$.) The top eigenvector $\Omega_{2k}$ of $t_{2k}$ is fixed by $\rho$. So by Lemma 2(a) this equals $\lambda_0(t_{2k})^{n_s}(g_\ell(u)+O(e^{-cn}))$ with $g_\ell(u)=\langle\Omega_{2k},MK\rho_uM\,\Omega_{2k}\rangle/\lambda_0(t_{2k})$, which knows nothing about $W$ or $n_s$. By Lemma 2 both prefactors equal $Y(n_s,2k)^{L}(1+O(e^{-cn}))$. Hence $F_W(u)^2=\prod_\ell g_\ell(u)+O(e^{-cn})$. Every sheet touches $2(d-2)$ coarse links, so the limit is the same for all $z$ and both $N$. $\square$

### 5. Lower bound

From here $n$ is even with $n^2/B\to K$ as $B\to\infty$, and $n_s,n_t\in\{n,2n\}$. Put $\theta=\varepsilon n_s$ and $a=\theta A\bar e_n$. Both are $O(n/B)$, so $n_t\theta^2=O(B^{-1/2})$.

**Claim.** $\mathrm{Tr}\,\hat T^{\,n_t}\ge\bar\Lambda^{n_t}e^{-n_ta-o(1)}$.

*Proof.* $\Psi(V,W)=\Omega_W(V)$ is a gauge invariant unit vector, so $\mathrm{Tr}\,\hat T^{\,n_t}\ge\langle\Psi,\hat T\Psi\rangle^{n_t}$. For $\gamma=0$, $\langle\Psi,\hat T\Psi\rangle=\|\Phi\|^2-\langle\Phi,(1-\kappa)\Phi\rangle$. For commuting $0\le\kappa_i\le1$ we have $0\le\sum(1-\kappa_i)-(1-\prod\kappa_i)\le\tfrac12(\sum(1-\kappa_i))^2$. With (4a), (4b), (4c) this gives $\bar\Lambda(1-a+O(\theta^2)+O(ne^{-cn}))$. For $\gamma>0$, $M_\gamma=1+\tfrac\gamma2S+O(\theta^2)$, because $\gamma n_s\le C\theta$. The first order term is a multiple of $\langle\Omega_W,S\,\Omega_W\rangle$, which is zero: $\Omega_W$ does not change under $V_\ell\to-V_\ell$ for a single $\ell$, and each term of $S$ changes sign. $\square$

### 6. Upper bound

**Claim.** $\mathrm{Tr}\,\hat T^{\,n_t}\le\bar\Lambda^{n_t}e^{-n_ta}(1+\eta(K)+o(1))$ as $B\to\infty$, where $\eta(K)\to0$ as $K\to\infty$.

Let $\chi_\nu$ be the characters of $G$. The functions $f_\nu=\prod_z\chi_{\nu_z}(P_z)$ are an orthonormal basis of the gauge invariant functions of $W$ alone, and $\Gamma_{z,x}f_\nu=(\nu_z^2-1)f_\nu$ for every $x$. Fix a whole number $J$. Every $\psi\in H$ is uniquely $\psi=(f+g)\Omega+\varphi$. Here $f$ is in the span of the $f_\nu$ with all $\nu_z\le J$, $g$ is in the closed span of the others, and $\varphi(\cdot,W)\perp\Omega_W$ for every $W$. Write $\Gamma_z$ for the operator $f_\nu\mapsto(\nu_z^2-1)f_\nu$.

**(6a)** If $J$ is large enough, and then $B$ is large enough depending on $J$, all $\psi\in H$ satisfy

$$\langle\psi,\hat T\psi\rangle\le\bar\Lambda\Big[(1-a+C_J\theta^2)\|f\|^2-\theta\langle f,\textstyle\sum_z\Gamma_zf\rangle+\big(1-a-\tfrac{\theta J^2}{80}\big)\|g\|^2+\tfrac{1+e^{-m_0}}2\|\varphi\|^2\Big].$$

*Proof for $\gamma=0$.* Put $u=K^{1/2}M\psi=(f+g)\Phi+\chi$ with $\chi=K^{1/2}M\varphi$. Then $\langle\psi,\hat T\psi\rangle=\|u\|^2-\langle u,(1-\kappa)u\rangle$. Also $\langle\Phi_W,\chi\rangle_V=\langle t_W\Omega_W,\varphi\rangle_V=0$, so

$$\|u\|^2\le(1+Ce^{-cn})\bar\Lambda\,(\|f\|^2+\|g\|^2+e^{-m_0}\|\varphi\|^2).$$

The other term has four parts.

- **Low with low.** $\langle f\Phi,(1-\kappa)f\Phi\rangle=\bar\Lambda\,(a\|f\|^2+\theta\langle f,\sum\Gamma_zf\rangle)+O(C_J\theta^2+C_Jne^{-cn})\bar\Lambda\|f\|^2$. This is step 5 with $f$ in front, using $\langle f\Phi,\Gamma_{z,x}f\Phi\rangle=\int\big(\sum_a|D_af|^2\Lambda+|f|^2e_{z,x}\Lambda+\tfrac12\sum_aD_a|f|^2\,D_a\Lambda\big)dW$.
- **Low with $\chi$.** At most $\varepsilon\|\Gamma(f\Phi)\|\,\|\chi\|\le C_J\theta\bar\Lambda\|f\|\|\varphi\|$.
- **Low with high.** The first order part is $\varepsilon\bar\Lambda\langle g,\Gamma f+An_s\bar e_nf\rangle=0$, because $f$ and $\Gamma f$ are orthogonal to $g$. What is left is $O(C_J\theta^2+C_Jne^{-cn})\bar\Lambda\|f\|\|g\|$.
- **The rest.** Let $w_0=g\Phi+\chi$. We show $\langle w_0,(1-\kappa)w_0\rangle\ge\theta\bar\Lambda\,(\tfrac{J^2}{40}\|g\|^2-C\|\varphi\|^2)$ once $J$ is large. Put $h(\Gamma)=\Gamma/(1+\Gamma/J^2)\le J^2$. For $B$ large, $1-\kappa_{z,x}\ge\tfrac\varepsilon2h(\Gamma_{z,x})$: for small $\nu$ by (4a), for large $\nu$ because $\rho_\nu$ decreases. The sum of these is at most 1, so $1-\kappa\ge\tfrac\varepsilon4\sum h(\Gamma_{z,x})$. Next, $\langle w_0,h(\Gamma_{z,x})w_0\rangle=\min_w\big(J^2\|w_0-w\|^2+\langle w,\Gamma_{z,x}w\rangle\big)$, and the best $w$ has $\|w\|\le\|w_0\|$. For any $w(V,W)$ let $\hat w(W)=\langle\Phi_W,w(\cdot,W)\rangle_V/\Lambda(W)$. Then $\hat w_0=g$, and $\|\hat w-g\|\le(1+o(1))\bar\Lambda^{-1/2}\|w-w_0\|$. By (4b), $\langle\hat w,\Gamma_{z,x}\hat w\rangle\le(2+o(1))\bar\Lambda^{-1}(\langle w,\Gamma_{z,x}w\rangle+C\|w\|^2)$. Let $g_z$ be the part of $g$ with $\nu_z>J$. There $\Gamma_{z,x}\ge J^2$, so
$$J^2\|g_z\|^2\le2\langle\hat w,\Gamma_{z,x}\hat w\rangle+2J^2\|\hat w-g\|^2\le5\bar\Lambda^{-1}\big(\langle w_0,h(\Gamma_{z,x})w_0\rangle+C\|w_0\|^2\big).$$
Add this up over $z$ and $x$, with $\sum_z\|g_z\|^2\ge\|g\|^2$ and $\|w_0\|^2\le2\bar\Lambda(\|g\|^2+\|\varphi\|^2)$.

Now collect. The product $\|f\|\|\varphi\|$ costs $C_J\theta^2\|f\|^2$ plus a small multiple of $\|\varphi\|^2$, because $\varphi$ has a gap of order one. The product $\|f\|\|g\|$ has a coefficient $O(\theta^2)$ and is harmless. Take $J$ large.

*For $\gamma>0$*, $u$ gains $\delta u=K^{1/2}M(M_\gamma-1)\psi$, with $\|\delta u\|\le C\theta\bar\Lambda^{1/2}\|\psi\|$. The first order pieces with $f$ on one side and $f$ or $g$ on the other are integrals against $\langle\Omega_W,S\,\Omega_W\rangle=0$, up to $O(C_J\theta^2)$. A piece with $f$ and $\varphi$ is treated like "low with $\chi$". The pieces with only $g$ and $\varphi$ are at most $C\theta\bar\Lambda(\|g\|^2+\|\varphi\|^2)$. Take $J$ larger. $\square$

**(6b)** For $n/2\le k\le2n$, $\mathrm{Tr}\,\hat T^k\le C\bar\Lambda^k$.

*Proof.* $M_\gamma$ changes this trace by a factor of at most $e^{C\gamma n^2}\le C$. For $\gamma=0$ the trace is an integral over the fields on the sheets, with weights $e^{B\tau}/c_0(B)$, of a product over $\ell$ of arrow partition functions in those fields. The links in the time direction act on the arrows as rotations, which are unitary and commute with $K$. So by Hölder's inequality for traces, each arrow partition function is at most the geometric mean, over the time steps, of $\mathrm{Tr}\,t_{n_s}[\cdot,\cdot]^k$ with that step's field frozen. By Lemma 2(b) that is at most $Y(n_s,k)$, and by Lemma 2(a) $Y(n_s,k)\le C\lambda_0(t_{n_s})^k$. What is left is flat glue on each sheet, $\sum_\nu\rho_\nu^{n_sk}$. It is at most $C$, because $n_sk\ge cB$ and $\rho_\nu\le\prod_{\mu=2}^{\nu}(1+(\mu-1)/B)^{-1}$. $\square$

*Proof of the claim.* By (6a) and the min-max principle, all but $J^{A}$ of the eigenvalues of $\hat T$ are at most $\bar\Lambda(1-a-\theta J^2/80)$. The others are at most $\bar\Lambda(1-a-\theta\sum_z(\nu_z^2-1)+C_J\theta^2)$ with $\nu_z\le J$. For the first group use the bound for half of the $n_t$ powers and (6b) with $k=n_t/2$ for the other half. Together,

$$\mathrm{Tr}\,\hat T^{\,n_t}\le\bar\Lambda^{n_t}e^{-n_ta}\Big[e^{C_Jn_t\theta^2}\Big(\sum_{\nu\ge1}e^{-\theta n_t(\nu^2-1)}\Big)^{A}+C\exp\big(n_ta-\tfrac{\theta n_tJ^2}{200}\big)\Big].$$

Here $\theta n_t$ stays between $K/3$ and $3K$, and $n_ta\le CK$. Take $J$ so large, depending on $K$, that the last term is at most $e^{-K}$. Then let $B\to\infty$. $\square$

### 7. The end

Steps 5 and 6 and Lemma 2(a) say that for $N\in\{2,4\}$ and $n_s,n_t\in\{n,2n\}$

$$\log Z(R)=|R|\log c_0(B)+L\log Y(n_s,n_t)-\varepsilon|R|\,\bar e_n+\omega,\qquad-o(1)\le\omega\le\eta(K)+o(1).$$

Let $R$ have sides $2,\dots,2,n,n$. In $\Delta(R)=2^d\log Z(R)-\log Z(2R)$ the terms with $|R|$ cancel, because $|2R|=2^d|R|$. The number $L$ grows by $2^{d-2}$, so

$$\Delta(R)\le2^{d-2}L\,D(n)+2^d\eta(K)+o(1).$$

Choose $K$, depending only on $d$, with $2^d\eta(K)\le1/(8C_d)$. By the input the rest goes to zero as $B\to\infty$. So $\Delta(R)\le1/(2C_d)$ for $B\ge B_0$, and Lemma 1 gives the claim with $m=(\log2)/n$ and $n\approx\sqrt{KB}$. $\blacksquare$

## What was checked

**Nothing, by anyone independent.** One AI worked it out and wrote it down in one session. While making this page it went through every line again. That turned up a few small slips, now fixed, and no gap. Not done:

- No skeptic has attacked it.
- No small case has been computed to test the formula in step 7.
- Nothing here is in Lean, apart from the doubling step for cubes mentioned in step 1.
- We read the input theorem and its proof, but did not check them. It is an AI-written preprint. A computer has checked a related statement about arrows, but not the one used here. See [[arrows-that-always-forget]].

If there is a mistake, we would look first at (4c), then at "the rest" in (6a).

## Impostor test

Our own check, using the list in the [skeptic's brief](https://github.com/Aptyll/Math/blob/main/ideas/SKEPTIC.md). Not an independent review.

- **Light, fine grid:** the line that fails is the **input**. Put U(1) in place of SU(2), and the arrows become clock hands on a flat sheet. Once $\beta$ is large, those are known to [forget only slowly](https://www.doi.org/10.1007/BF01208273) (a theorem from 1981). So the argument says nothing about light with a weak force, as it should. Everything else in the proof would go through for light, with small changes.
- **Five dimensions:** no line fails, since the claim covers every $d\ge3$. That is not a contradiction, because the coarse steps stay long. But it is a warning: nothing here uses four dimensions, so this argument alone cannot reach real space.
- **Extra fields:** the step that fails is "each $V_\ell$ is exactly the arrow model". The claim is only about glue alone.
- **Light in three dimensions:** the input fails again when $\beta$ is large. Light does have a gap there, for another reason, so our argument is simply silent.

## Next step

Where to pick this up, in order:

1. **Send a skeptic**, with this page and the skeptic's brief only.
2. **Test step 7 on a small case.** With U(1) and a small $\beta$ the same formula should hold, and small rings can be solved exactly on a computer.
3. **Firm up the input.** Either check the periodic O(4) theorem itself, or derive it from the statement that Lean has checked.
4. **Make two directions continuous.** Let the two fine steps shrink to nothing while the coarse step stays fixed. That needs $B$ to grow like the square of the arrows' forgetting distance, and sharper bounds than ours. It would be a gap that survives half of the journey to real space.
5. **The other half** is the real problem: shrink the coarse steps too. We have no idea for that. See [[why-the-arrow-trick-stops-at-glue]] and [[can-the-zoom-stall]].
