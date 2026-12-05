#import "/.agents/skills/teaching-complex-ideas/typst-template/teaching.typ": note-ilm, hook, check, navy, teal, gray

#let conj(x) = math.overline(x)
#let bulge = text(fill: teal)[$bold(b)$]

#show: note-ilm.with(
  title: [The QZ Algorithm: From Two Rotations to a Working Implementation],
  authors: "Amp",
  abstract: [
    How do you implement the algorithm behind a generalized eigensolver, rather than
    merely call it? Starting with a two-dimensional pencil whose eigenvalues are
    1.5 and 2, we derive both unitary actions, triangularize the pair by hand, and
    follow the same actions through a four-dimensional bulge chase. A runnable
    Octave implementation performs the dense reduction, chooses complex shifts,
    chases bulges, detects splits, and accumulates the Schur factors. It is a
    teaching solver for small pencils with well-conditioned, nonsingular second
    matrix—not a production replacement. Infinite eigenvalues, real double shifts,
    eigenvectors, and reordering are explained separately so that the implemented
    scope is unmistakable.
  ],
  bibliography: bibliography("refs.bib"),
)

= Start with a problem that inversion cannot always solve

A generalized eigenvalue problem asks for a nonzero vector $x$ and a scalar
$lambda$ such that $A x = lambda B x$. For example, a vibration model
$M x'' + K x = 0$ gives $K v = omega^2 M v$ after substituting a sinusoidal
motion: the two matrices represent stiffness and mass, and the eigenvalue is a
squared frequency. More general models need not have symmetric or positive
definite matrices. QZ solves this general dense, nonsymmetric problem.

If $B$ is invertible, you could compute eigenvalues of $B^(-1) A$.
But explicit inversion introduces avoidable numerical error, destroys useful
structure, and fails for singular $B$. The pair

$ A - lambda B $ <eq:pencil>

is called a *matrix pencil*: a whole family of matrices, with $lambda$ as its knob.
Its eigenvalues are the values that make the matrix singular. A *regular* pencil
has a determinant that is not the zero polynomial. Regular does not mean either
matrix is invertible. For $A = "diag"(2,3)$ and $B = "diag"(1,0)$, the pencil is
regular and has one finite eigenvalue, 2, and one eigenvalue at infinity.

Instead of forcing every eigenvalue into a floating-point quotient, represent it
by a homogeneous pair $(alpha,beta)$:

$ beta A x = alpha B x, quad lambda = alpha / beta quad (beta != 0). $

Multiplying both scalars by the same nonzero number changes nothing. If $beta=0$
and $alpha != 0$, the eigenvalue is infinite: $B x=0$. The pair $(0,0)$ is not
an eigenvalue you can divide; it signals singular-pencil or severe numerical
degeneracy issues. A tiny nonzero $beta$ can represent a very large *finite*
eigenvalue, not necessarily an exact infinity @lapackguide.

*Our implementation route.* We allow complex arithmetic, even for real input,
so the final matrices can both be triangular. We implement the finite,
well-conditioned-$B$ branch completely. We do not silently delegate the sweep
to `qz`, `eig`, or `hess`. We do use the existing Householder `qr` primitive.
The general QZ algorithm also handles singular $B$; section 9 explains the extra
zero-chasing branch our teaching implementation refuses.

= What are we trying to compute?

The desired generalized Schur decomposition consists of two unitary coordinate
changes $Q,Z$ and two upper triangular matrices $S,T$:

$ Q^H A Z = S, quad Q^H B Z = T,
  quad Q^H Q = Z^H Z = I. $ <eq:contract>

The superscript $H$ means conjugate transpose; for real data it is just transpose.
$Z$ changes the unknown's coordinates: $x=Z y$. $Q^H$ combines the equations.
They are different roles, so they need not be the same matrix. Both actions
must be applied to *both* members of the pencil. Their determinants are nonzero,
so the values making the pencil singular are unchanged.

Because the transformed pencil is triangular,

$ det(beta S-alpha T) = product_(j=1)^n (beta s_(j j)-alpha t_(j j)). $

Thus its homogeneous eigenvalue pairs are $(s_(j j),t_(j j))$. This is why
triangularizing *two matrices together* solves the problem. We conventionally
rotate column phases so the diagonal of $T$ is nonnegative real.

*Do not confuse Schur vectors with eigenvectors.* Columns of $Z$ form a unitary
basis, not in general individual eigenvectors. For an eigenvalue pair, solve
$(beta S-alpha T)y=0$ by triangular back substitution, then use $x=Z y$.
The leading $k$ columns of $Z$ instead span a right *deflating subspace*: both
$A$ and $B$ map it into the space spanned by the leading $k$ columns of $Q$.
This is the object used by the companion Riccati note.

The whole implementation has three stages:

#table(
  columns: (1fr, 2fr, 1fr), stroke: 0.4pt,
  table.header([Stage], [What becomes zero], [Cost]),
  [Dense reduction], [$B$: below diagonal; $A$: below first subdiagonal], [$O(n^3)$],
  [QZ sweeps], [Chase a small departure from those bands downwards], [$O(n^2)$ per sweep],
  [Deflation], [Small subdiagonals of $A$ split off converged blocks], [Scan: $O(n)$],
)

There is no fixed theorem that a particular shift converges within a given
number of sweeps. Dense QZ is usually cubic overall in practice; the code
enforces a sweep limit and reports failure instead of hanging.

= The only two local actions you need

First solve a two-entry problem. Given a column $(a,b)^T$, find a unitary
matrix that sends it to $(r,0)^T$, where $r=sqrt(abs(a)^2+abs(b)^2)$.
For $r != 0$, use

$ G(a,b) = 1/r mat(conj(a),conj(b);-b,a). $ <eq:left>

Multiplication makes the bottom entry $(-b a+a b)/r=0$, and the top entry
$(abs(a)^2+abs(b)^2)/r=r$. The rows have norm one and are orthogonal,
so $G^H G=I$. The conjugates are essential for complex data. Compute $r$
with `hypot(abs(a),abs(b))`, not by squaring potentially huge numbers.
If both inputs vanish, choose the identity.

For a *row* $(a,b)$, we instead need $(a,b)R=(0,r)$. The right action is

$ R(a,b) = 1/r mat(b,conj(a);-a,conj(b)). $ <eq:right>

The first output is $(a b-b a)/r=0$; the second is $r$. Again $R^H R=I$.
Do not reuse a left annihilator on the right without deriving which entry it
zeros. That mistake preserves unitarity yet destroys the intended band.

Suppose the current pair obeys $H=Q^H A Z$, $T=Q^H B Z$. Embed one of these
two-by-two matrices into coordinates $j,j+1$. Then update

$ H <- G H, quad T <- G T, quad Q <- Q G^H, $
$ H <- H R, quad T <- T R, quad Z <- Z R. $ <eq:updates>

The accumulator rule follows by substitution:
$(Q G^H)^H A Z=G Q^H A Z$. Notice that $Q$ is postmultiplied by the
*conjugate transpose* of the matrix applied on the left. The teaching code's
contract differs from Octave's built-in `qz` output convention; section 10
shows both explicitly.

#check[If only $H$ is rotated and $T$ is left alone, have we preserved the pencil?]
No. Equivalence is $(H,T) -> (G H R,G T R)$, with the same $G,R$.
Rotating one matrix changes the determinant polynomial in general. A residual
check against both original matrices detects this, while an orthogonality
check alone does not.

= Reduce once: Hessenberg–triangular form

An upper Hessenberg matrix has just one allowed subdiagonal. This band makes
the iterative work cheap. We want

$ H = mat(times,times,times,times;times,times,times,times;
  0,times,times,times;0,0,times,times), quad
  T = mat(times,times,times,times;0,times,times,times;
  0,0,times,times;0,0,0,times). $ <eq:bands>

Here $times$ means an entry allowed to be nonzero, not multiplication.

*First triangularize $B$.* A Householder QR factorization gives $B=Q_0 T$.
Set $H=Q_0^H A$, $Q=Q_0$, and $Z=I$. Both matrices have undergone the same
left transformation. If you implement QR yourself, a Householder reflector
annihilates the tail of a column in one operation: for a nonzero column $v$,
choose $rho=-"phase"(v_1) norm(v)$, $u=v-rho e_1$, and
$F=I-2u u^H/(u^H u)$, with phase 1 if $v_1=0$. Then $F v=rho e_1$.
Apply the reflector to both matrices, use identity for a zero column, and
use scaled norm routines in floating point. Our code reuses `qr` for this stage.

*Then remove the unwanted part of $H$ without undoing triangular $T$.* For
column $k=1,...,n-2$, work *bottom-up*, $i=n,...,k+2$:

+ Form $G$ from $(H_(i-1,k),H_(i,k))$. Apply it to rows $i-1,i$ of $H,T$,
  and accumulate $Q$. Set the annihilated $H_(i,k)$ to exact zero.
+ The left action has filled just one entry below triangular $T$:
  $T_(i,i-1)$. Form $R$ from the *row* $(T_(i,i-1),T_(i,i))$.
  Apply it to columns $i-1,i$ of both matrices, and accumulate $Z$.
  Set $T_(i,i-1)$ to exact zero.

Why do previous columns stay zero? Since $i-1>k$, their two entries in those
rows are already zero, and combining zeros cannot refill them. The right
action touches columns $i-1,i$, both strictly to the right of $k$.
Nonadjacent row rotations would fill several entries of $T$; adjacent rotations
are what make the one-entry repair sufficient.

The implementation independently scales $A$ and $B$ by their Frobenius norms
before this reduction, uses shifts for the *scaled* pencil, and restores the
two scales at the end. Scaling both matrices by different factors does change
their intermediate eigenvalue ratios. The computed $Q,Z$ also reconstruct
the original pencil after those scales are restored; this does not claim
that scaled and unscaled iterations choose identical rotations.
Always read the eigenvalues from the final, rescaled $S,T$.

= A complete two-dimensional step, by hand

Take

$ H=mat(2,1;1,2), quad T=mat(1,1/2;0,1). $

The determinant is
$det(H-lambda T)=(2-lambda)^2-(1-lambda/2)=lambda^2-(7/2)lambda+3$.
The eigenvalues are 1.5 and 2. Choose shift $mu=2$, represented by
$(alpha,beta)=(2,1)$. The first column of $beta H-alpha T$ is $(0,1)^T$.
Our left action is therefore $G=mat(0,1;-1,0)$, giving

$ G H=mat(1,2;-2,-1), quad G T=mat(0,1;-1,-1/2). $

We have not triangularized either matrix yet. We have created the entry
$T_(2,1)=-1$. Repair the row $(-1,-1/2)$ using

$ R=1/sqrt(5) mat(-1,-2;2,-1). $

Now multiply both matrices on the right:

$ G H R=1/sqrt(5) mat(3,-4;0,5), quad
  G T R=1/sqrt(5) mat(2,-1;0,5/2). $ <eq:hand>

Both are triangular! Their diagonal ratios are $3/2$ and $2$. An exact shift
has landed at the *bottom*, and the bottom subdiagonal is now zero. This is
deflation, not eigenvalue reordering. The transformations here are $Q=G^H$
and $Z=R$, so reconstructing with $Q S Z^H$ returns the original $H$.

Why did this work? The left action aligned the shifted column with the first
coordinate. The right action repaired the second matrix's triangle. For an
exact eigenvalue of this two-by-two pencil, those two requirements also
force the other subdiagonal to vanish. A nearby shift usually produces a
small rather than an exactly zero subdiagonal. In higher dimensions the
same repair creates one extra entry farther down, which we now follow.

= The hardest step: chasing a bulge

Let the active unreduced block be rows and columns $l,...,m$.
Choose a homogeneous shift $(alpha,beta)$ near an eigenvalue of its trailing
two-by-two block. To begin, form the two entries

$ u=mat(beta H_(l,l)-alpha T_(l,l); beta H_(l+1,l)). $ <eq:start>

There is no $T_(l+1,l)$ term because triangular $T$ makes it zero. Apply
$G(u_1,u_2)$ to rows $l,l+1$. It creates a subdiagonal $T_(l+1,l)$.
Repair it with a right rotation on columns $l,l+1$. That repair mixes
$H_(l+2,l+1)$ into the previously zero $H_(l+2,l)$.
*This entry, one below the allowed Hessenberg band, is the bulge.*

#let pattern(h, t) = grid(columns: (1fr,1fr), gutter: 8pt,
  align(center)[$H$: #h], align(center)[$T$: #t])
#figure([
  #text(fill: navy, weight: "bold")[1. Start: both bands intact]
  #pattern(
    $mat(times,times,times,times;times,times,times,times;0,times,times,times;0,0,times,times)$,
    $mat(times,times,times,times;0,times,times,times;0,0,times,times;0,0,0,times)$)
  #v(7pt)
  #text(fill: navy, weight: "bold")[2. Left rows 1,2: a forbidden entry in T]
  #pattern(
    $mat(times,times,times,times;times,times,times,times;0,times,times,times;0,0,times,times)$,
    $mat(times,times,times,times;bulge,times,times,times;0,0,times,times;0,0,0,times)$)
  #v(7pt)
  #text(fill: navy, weight: "bold")[3. Right columns 1,2: T repaired, H bulges]
  #pattern(
    $mat(times,times,times,times;times,times,times,times;bulge,times,times,times;0,0,times,times)$,
    $mat(times,times,times,times;0,times,times,times;0,0,times,times;0,0,0,times)$)
  #v(7pt)
  #text(fill: navy, weight: "bold")[4. Left rows 2,3; right columns 2,3: bulge moves]
  #pattern(
    $mat(times,times,times,times;times,times,times,times;0,times,times,times;0,bulge,times,times)$,
    $mat(times,times,times,times;0,times,times,times;0,0,times,times;0,0,0,times)$)
  #v(7pt)
  #text(fill: navy, weight: "bold")[5. Left rows 3,4; right columns 3,4: bulge exits]
  #pattern(
    $mat(times,times,times,times;times,times,times,times;0,times,times,times;0,0,times,times)$,
    $mat(times,times,times,times;0,times,times,times;0,0,times,times;0,0,0,times)$)
], caption: [Successive states in a four-dimensional sweep. The teal b marks
  a forbidden, temporary entry. Allowed subdiagonals of H are not bulges.
  The final state restores the band, not necessarily full triangularity.]) <fig:chase>

For each subsequent position $j=l+1,...,m-1$:

+ Build $G$ from $(H_(j,j-1),H_(j+1,j-1))$ to eliminate the *incoming*
  bulge, not the allowed subdiagonal $H_(j+1,j)$.
+ Apply $G$ to rows $j,j+1$ of both matrices and accumulate $Q$.
  Explicitly zero $H_(j+1,j-1)$.
+ Build $R$ from $(T_(j+1,j),T_(j+1,j+1))$, repair $T$ by acting on columns
  $j,j+1$, accumulate $Z$, and explicitly zero $T_(j+1,j)$.
+ This creates the *next* bulge $H_(j+2,j)$ if $j+2<=m$. Repeat.

The last pair has no row $m+1$ into which it could create a new bulge.
Thus the disturbance leaves the bottom. There are $m-l$ rotation pairs,
each updating two length-$n$ rows or columns: $O(n^2)$ per full sweep,
including the accumulated factors. The code updates full rows and columns
for clarity; a tuned implementation restricts the ranges using the known zeros.

*Why a shift at the top helps the bottom.* For reasoning only, suppose $T$
is invertible and consider $C=H T^(-1)$. The first column of
$(C-mu I)$ is proportional to the first column of $(H-mu T)$, since
$T^(-1)e_l=e_l/T_(l,l)$ within the active block. A left/right equivalence
also gives $C' = L C L^H$, because the right action cancels between $H'$
and $T'$. The starting direction and band restoration therefore realize
an implicit shifted QR step on this Hessenberg $C$ (up to unitary phase
conventions, in the unreduced finite case). This is the implicit-Q principle:
we never form $C$, but perform its shifted similarity through the pair.
Shifts near a trailing eigenvalue tend to decouple that eigenvalue at the
bottom. The band argument proves cheap equivalence, not guaranteed or
monotonic convergence for every pencil @zhgeqz.

To see the intended convergence mechanism, write an explicit shifted QR
factorization $C-mu I=U R_c$. Then
$U^H C U=R_c U+mu I$: the triangular factor has moved to the left.
For an exact simple shift on an unreduced Hessenberg block, the first
$n-1$ columns are independent, so singular $C-mu I$ gives
$(R_c)_(n,n)=0$. Its last row is zero, making the last row of the transformed
$C$ equal to $(0,...,0,mu)$. The shifted eigenvalue has decoupled at the
bottom. For a nearby shift, a small final diagonal of $R_c$ makes that
coupling small instead. QZ realizes this mechanism without explicitly
forming $C$ or its QR factorization on every sweep.

#check[After the first right repair, what does the next left action eliminate?]
It eliminates $H_(l+2,l)$ using rows $l+1,l+2$. Not $H_(l+2,l+1)$:
that entry is an allowed Hessenberg subdiagonal. Zeroing the wrong entry
can keep all factors unitary while preventing the desired QZ sweep.

= Shifts, splits, and the iteration loop

== Compute a trailing shift without an inverse

For a trailing block $H_2=mat(h_11,h_12;h_21,h_22)$ and
$T_2=mat(t_11,t_12;0,t_22)$, expand its determinant:

$ det(H_2-mu T_2)=c_2 mu^2+c_1 mu+c_0, $
$ c_2=t_11 t_22, quad c_0=h_11 h_22-h_12 h_21, $
$ c_1=-h_11 t_22-h_22 t_11+h_21 t_12. $

The last term in $c_1$ is easy to miss; this is not generally the ordinary
eigenproblem of $H_2$. Allow a complex square root so a real pencil with
nonreal eigenvalues keeps moving. Normalize the three coefficients first.

To avoid cancellation in the quadratic formula, select the sign of
$d=sqrt(c_1^2-4c_2 c_0)$ so $"Re"(conj(c_1)d)>=0$, and form
$q=-(c_1+d)/2$. The roots are represented by the pairs $(q,c_2)$ and
$(c_0,q)$, rather than dividing immediately. If $q=0$ here, both roots
are zero; use $(0,1)$. This special case relies on $c_2 != 0$, which our
finite branch requires. Normalize each pair by its largest magnitude.

Choose the pair nearest $(H_(m,m),T_(m,m))$. Our code uses chordal distance

$ d_c((alpha,beta),(a,b)) =
  abs(alpha b-beta a)/(sqrt(abs(alpha)^2+abs(beta)^2) sqrt(abs(a)^2+abs(b)^2)). $

This is independent of homogeneous scaling, finite at infinity, and avoids
potentially huge quotients. The precise choice of trailing shift is a heuristic;
it is not identical to LAPACK's shift formula. Every twentieth unsuccessful
sweep, the code uses the exceptional pair
$(H_(m,m)+abs(H_(m,m-1)),T_(m,m))$ to help break stagnation. This does not
guarantee convergence. The supplied code limits total sweeps to $200n$.

== Decide when a zero is numerically justified

In exact arithmetic, $H_(j,j-1)=0$ divides a Hessenberg–triangular pair into
upper block triangular pieces. The determinant factors, so the diagonal
blocks can be processed separately even though upper-right couplings remain.
In floating point, we explicitly set it to zero only when

$ abs(H_(j,j-1)) <= max("safmin",10 epsilon
  (abs(H_(j-1,j-1))+abs(H_(j,j)))). $ <eq:deflate>

Here $epsilon$ is machine precision, and safmin is the smallest normal positive
number. This is a simple teaching criterion, not LAPACK's full family of
deflation tests. Do not use a fixed tolerance such as 0.000001 regardless of scale.
The deleted entry is a small perturbation of the pencil; its size should track
roundoff, not the units chosen for the data.

Scan all current subdiagonals. If the bottom one vanishes, decrement $m$
and reset the stagnation counter. Otherwise find the nearest zero above it;
the block below that zero is $l:m$. Sweep only that block's indices, but update
full rows and columns of both matrices and full accumulator columns. Updating
only the square active block would omit upper-right couplings and break the
global reconstruction identities.

```text
QR-reduce B; reduce A to Hessenberg while repairing B
m = n
while m > 1:
    test all subdiagonals up to m for smallness
    if H[m,m-1] == 0: m -= 1; continue
    l = first index of the unreduced block ending at m
    check that this finite-branch implementation can handle T
    choose (alpha,beta) from trailing 2x2 pencil
    for j = l,...,m-1:
        left rotation: shifted starting column, or incoming H bulge
        right rotation: repair T, creating the next H bulge
    count sweep; stop with an error if the limit is exceeded
fix diagonal phases of T; restore input scales
```

The assignments of exact zero in reduction and bulge chasing record entries
that a constructed rotation has just annihilated. They are not arbitrary
truncations of unwanted data. The subdiagonal deflation assignment is different:
it accepts a small backward perturbation. Both belong in the residual budget.

= Run the code, and check more than eigenvalues

Save or use the supplied `scripts/qz_teaching.m`. In Octave, from the repository
root, run:

```octave
addpath('Mathematics/qz-algorithm/scripts');
A = [4,2,-1,3;1,3,2,-2;0,2,1,1;0,0,1,2];
B = [2,1,0,-1;0,3,1,2;0,0,2,1;0,0,0,1];
[S,T,Q,Z,info] = qz_teaching(A,B);
lambda = diag(S)./diag(T);  % safe here: well-conditioned B
norm(Q'*A*Z-S,'fro')/norm(A,'fro')
norm(Q'*B*Z-T,'fro')/norm(B,'fro')
```

This example needs 11 sweeps on the tested Octave installation. Its eigenvalues
are approximately −0.5800, 2.2318, and 1.4241 ± 1.0304i. Order is not prescribed.
The first sweep records the following scaled intermediate entries; QR phases
and unitary conventions matter, so these numbers describe the supplied code,
not every valid QZ implementation.

#figure(table(
  columns: (auto,auto,auto,auto), stroke: 0.4pt,
  table.header([$j$], [action], [$T_(j+1,j)$], [next bulge $H_(j+2,j)$]),
  [1], [left], [−0.338440], [0],
  [1], [right], [0], [0.243504],
  [2], [left], [−0.301696], [0],
  [2], [right], [0], [0.092430],
  [3], [left], [−0.381509], [no row 5],
  [3], [right], [0], [no row 5],
), caption: [Actual entries from `info.trace`, matching the successive zero
  patterns in #ref(<fig:chase>). The incoming bulge is eliminated before each
  new one is formed. After the last right repair, both bands are restored.])

The companion verification script is run with

```sh
octave --no-gui --quiet Mathematics/qz-algorithm/scripts/verify_qz.m
```

It constructs 40 dense complex pencils of sizes 2 through 6 with a known
spectrum *before* running the solver: choose upper triangular $S_0,T_0$
whose diagonal ratios are prescribed, then mix them with independent unitary
matrices $A=U S_0 V^H$, $B=U T_0 V^H$. Off-diagonal couplings are nonzero.
Some cases have a zero eigenvalue; some multiply $A$ by $10^8$ and $B$ by
$10^(-4)$. A conjugate-pair case, an internal split, zero $A$, a scalar case,
and singular-$B$ refusal are checked separately. This tests actual iteration,
not just rejection of invalid input.

#block(breakable: false)[
  #table(
    columns: (2fr,1fr), stroke: 0.4pt,
    table.header([Check over the 40 manufactured pencils], [Worst observed]),
    [Relative equivalence error, maximum for A and B], [$2.472 times 10^(-15)$],
    [Unitarity error, maximum for Q and Z], [$3.891 times 10^(-15)$],
    [Relative below-diagonal norm, maximum for S and T], [0, explicitly annihilated],
    [Matched spectral error / maximum(1, largest expected modulus)], [$2.033 times 10^(-15)$],
    [Sweeps], [at most 18],
  )
]

The spectrum check matches unordered outputs to the independently prescribed
eigenvalues. At a zero eigenvalue, relative eigenvalue error is undefined.
If other eigenvalues are of size $10^12$, a roundoff-scale absolute error near
zero can be about 0.0002. We therefore report absolute spectral error normalized
by the whole expected spectrum's scale, *not* claim relative accuracy of that
zero eigenvalue. The four-dimensional example also agrees with built-in
Octave/LAPACK QZ to $1.132 times 10^(-15)$ in absolute matched spectral error.

*Keep all four checks.* A unitary but wrongly oriented rotation can satisfy
equivalence and unitarity while never reaching Schur form. Artificially
zeroing a whole lower triangle can satisfy structure but ruin equivalence.
Returning the wrong diagonal ratios can pass the first three checks unless
the expected spectrum is independently known. Small backward error also does
not imply small forward eigenvalue error for an ill-conditioned pencil.

= What a production implementation adds

== Zero diagonals of T and eigenvalues at infinity

Our function rejects `rcond(B) <= 1e-12` and refuses a small active diagonal
of $T$ (at most $100epsilon norm(T)$). These are conservative *scope guards*,
not tests that a pencil is singular. A regular pencil with singular $B$ is
perfectly legitimate QZ input, but not supported by this teaching solver.

For instance $H=mat(2,1;1,3)$, $T=mat(1,0;0,0)$ has determinant
$5-3lambda$: one finite eigenvalue $5/3$ and one infinity. The bottom row
of $T$ is zero. A right action formed from the bottom row $(1,3)$ of $H$
can make $H_(2,1)=0$ while keeping the zero row of $T$ zero. This isolates
the bottom infinite pair without dividing by $T_(2,2)$.

If the zero is inside triangular $T$, rather than already at its bottom,
paired transformations chase the zero diagonal down through the active block
while restoring the Hessenberg band. This is *zero chasing*, a separate
branch from the finite-shift chase. LAPACK `ZHGEQZ` explicitly tests both
small $H_(j,j-1)$ and small $T_(j,j)$; its source has a section named
“Only test 2 passed — chase the zero to T(ILAST,ILAST)” and then the
bottom-row isolation step. To extend this code, port and test that branch;
do not set a tiny $T_(j,j)$ to 1 or simply continue with a quotient @zhgeqz.
Arbitrary singular pencils require still more analysis; QZ is not a complete
Kronecker-structure solver.

== Real arithmetic, double shifts, and practical robustness

For real inputs, a production real QZ retains $2 times 2$ diagonal blocks of
$S$ for conjugate eigenvalues while keeping $T$ triangular. Diagonal ratios
are insufficient inside those blocks: solve each small generalized problem.
Keeping conjugate shifts together permits real arithmetic. In a finite-block
derivation, their polynomial is
$p(C)=C^2-2"Re"(mu)C+abs(mu)^2 I$. It has real coefficients and its
starting vector spans up to three coordinates, so double-shift chasing uses
larger local transformations than the two-entry single-shift recipe here.
We have *not* implemented a real double-shift sweep. Complex single-shift QZ
is itself a legitimate algorithm, as LAPACK `ZHGEQZ` demonstrates.

Production routines also add safe scaling down to underflow boundaries,
carefully selected exceptional shifts, stronger deflation tests, balancing,
blocked or multishift updates, and error/status reporting. Our use of `hypot`,
coefficient scaling and homogeneous pairs mitigates specific problems;
it does not protect every product or Frobenius norm against extreme exponents.
Repeated or defective eigenvalues may converge slowly or be ill-conditioned.
The sweep limit is an honest failure boundary, not a correctness proof for
all accepted inputs. Use LAPACK-backed `qz` for real applications.

= Eigenvectors, ordering, and library conventions

Once $(S,T)$ is triangular, choose pair $(alpha_j,beta_j)$. For a simple
eigenvalue at index $j$, set $y_j=1$ and $y_(j+1:n)=0$, and solve backwards:

$ y_i=- frac(sum_(k=i+1)^j (beta_j S_(i,k)-alpha_j T_(i,k))y_k,
  beta_j S_(i,i)-alpha_j T_(i,i)), quad i=j-1,...,1. $

Then $x=Z y$. Scale $y$ during the solve to avoid overflow. Repeated
eigenvalues or tiny denominators require a robust eigenvector routine such
as `xTGEVC`, not blind division. Check the homogeneous eigenvector residual
$norm(beta_j A x-alpha_j B x)$ with an appropriate matrix/vector scale.

*Reordering is separate.* Sorting the eigenvalue array does not reorder the
Schur factors. For stable/unstable subspaces, use a block-aware reordering
routine such as `ordqz`; real conjugate pairs must move together. Our solver
returns an unordered decomposition and does not implement block swapping.

```octave
% Our teaching contract:
[S,T,Q,Z] = qz_teaching(A,B);  % S = Q'*A*Z

% Octave's library contract (different left factor convention):
[S,T,Qleft,Z] = qz(A,B,'complex');  % S = Qleft*A*Z
Q = Qleft';                       % now S = Q'*A*Z
```

With real output, use `ordeig(S,T)` rather than diagonal ratios for the
$2 times 2$ blocks. The LAPACK/SciPy decomposition convention is the same
as #ref(<eq:contract>). Check the particular library's documentation instead
of transplanting an accumulator formula from another convention.

#check[Is a smaller bottom subdiagonal enough to validate a QZ implementation?]
No. It might have been deleted without an equivalent transformation. Require
equivalence for both matrices, unitarity for both factors, both triangular
structures, and eigenvalue agreement on independently designed examples.
Add a conjugate-pair example to catch a real-only square root and an internal
split to catch incorrect active-block bookkeeping.

= Complete Octave implementation

The listing below is read directly from the runnable source, so the printed
algorithm and executable cannot drift. It is Octave syntax: `endif`, `endfor`,
`+=`, and `!` would need small syntax changes for MATLAB. The apostrophe
operator is *conjugate* transpose. The helpers implement the two unitary
actions and the trailing quadratic—not calls to a hidden QZ solver.

#raw(read("scripts/qz_teaching.m"), lang: "octave", block: true)

= Sources and further reading

*Consulted:* LAPACK's Users' Guide section on generalized eigenvalues,
Schur forms, deflating subspaces and staged reduction @lapackguide; and the
reference `ZHGEQZ` source, including its single-shift sweep, homogeneous
outputs, exceptional shifts and zero-diagonal branch @zhgeqz. Octave's local
`help qz` was checked for its left-factor convention. Numerical results come
from the accompanying `verify_qz.m` executed with GNU Octave.

*Historical reference, not consulted in full:* Moler and Stewart's 1973 paper
introducing QZ @molerstewart. The implementation here follows the same
Hessenberg–triangular, paired-transformation idea, but is intentionally not a
line-for-line port of production LAPACK.

For an application of the resulting stable deflating subspace, see the
repository's *Solving the Algebraic Riccati Equation with the QZ Algorithm*.
That application note and this implementation note answer different questions:
how to use the Schur subspace, and how the Schur factors are computed.
