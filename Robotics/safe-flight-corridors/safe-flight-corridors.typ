// Build: typst compile --root . Robotics/safe-flight-corridors/safe-flight-corridors.typ Robotics/safe-flight-corridors/safe-flight-corridors.pdf
#set document(title: "Safe Flight Corridors: From a Route to a Flyable Curve", author: "Amp")
#set page(paper: "a4", margin: (x: 22mm, y: 20mm), numbering: "1",
  header: context if counter(page).get().first() > 1 {
    text(size: 9pt, fill: rgb("667085"))[SAFE FLIGHT CORRIDORS / Geometry, timing, and feasibility]
  })
#set text(font: "Libertinus Serif", size: 11pt)
#set par(justify: true, leading: 0.65em)
#set heading(numbering: "1.")
#set math.equation(numbering: "(1)")
#show heading: set text(fill: rgb("16324f"))
#let insight(body) = block(width: 100%, inset: 10pt, fill: rgb("eef6f5"),
  stroke: (left: 3pt + rgb("157f78")), body)

#text(size: 10pt, fill: rgb("157f78"))[ROBOTICS · CONVEX OPTIMIZATION · QUADROTOR PLANNING]
#v(8pt)
#text(size: 27pt, weight: "bold", fill: rgb("16324f"))[Safe Flight Corridors]
#v(4pt)
#text(size: 15pt)[From a route to a flyable curve]
#v(12pt)
#insight[Do not ask one optimizer to discover which side of every obstacle to fly on.
First choose a route. Then surround it with overlapping convex free-space regions.
Inside that chosen corridor, optimizing a smooth curve becomes much easier.]

This note teaches the central construction of Liu et al. @liu2017corridors:
graph search supplies a piecewise-linear skeleton, convex decomposition supplies
a safe flight corridor, and a quadratic program supplies a polynomial trajectory.
Receding-horizon planning repeats this construction as the local map changes.

*Source boundary.* The paper's bibliographic record and abstract were verified;
its full text was not accessible during preparation. The derivations and numerical
examples below are self-contained teaching constructions, not a reproduction of
the authors' implementation. In particular, the Bernstein certificate in Section 5
is an explanatory sufficient condition, not a claim about the polynomial basis or
continuous-time certification used in the 2017 paper. No experimental result below
is presented as an independent replication.

= Why isn't a collision-free path enough?

A path is a geometric object, $gamma(s)$; a trajectory is a timed motion,
$p(t)=gamma(s(t))$. Search on an occupancy grid can find a polyline that avoids
occupied cells. But its sharp corners cannot be traversed at nonzero speed by a
vehicle with bounded acceleration. Smoothing the corners afterward can cut through
an obstacle. Safety and smoothness must therefore be solved together.

For obstacles $cal(O)_j$, the condition $p(t) in.not union_j cal(O)_j$ is generally
nonconvex. Even outside one convex obstacle, going left and going right are two
different choices whose average may pass straight through it. The corridor makes
that discrete route choice *before* continuous optimization.

#insight[The convexity is conditional: fix the corridor assignment and segment durations.
The resulting QP is convex; the whole navigation problem is not thereby globally convex.]

#pagebreak()
= Replace “outside obstacles” with “inside these rooms”

Let $cal(F)$ be free *configuration space*: a point denotes the robot's reference
position, with body size already accounted for. Choose a sequence of polyhedra
$ cal(P)_i = {x in bb(R)^3 : A_i x <= b_i}, quad cal(P)_i subset.eq cal(F), $
with consecutive intersections nonempty. The safe flight corridor is their union,
$cal(S)=union_i cal(P)_i$. Each room is convex, although the union need not be.

Assign polynomial piece $p_i$ to room $cal(P)_i$. At the switching time, continuity
requires $p_i(T_i)=p_(i+1)(0)$, so that shared point must lie in
$cal(P)_i ∩ cal(P)_(i+1)$. Merely proving that rooms overlap does not enforce
this equality. Conversely, a feasible joint trajectory cannot jump between rooms.

#figure(
  caption: [An original 2-D slice of a corridor. The lower-left and upper-right
    rooms overlap in the center. The route bends through the overlap while staying
    in the rooms. The obstacle is outside both. The 3-D analogue uses polyhedra.],
  box(width: 100%, height: 5.0cm)[
    #place(dx: 0.9cm, dy: 2.0cm)[#rect(width: 7.1cm, height: 2.2cm,
      fill: rgb("e3f1f0"), stroke: 1pt + rgb("157f78"))]
    #place(dx: 6.0cm, dy: 0.3cm)[#rect(width: 7.1cm, height: 2.7cm,
      fill: rgb("dfeaf6"), stroke: 1pt + rgb("3f5f9a"))]
    #place(dx: 3.5cm, dy: 0.45cm)[#rect(width: 1.8cm, height: 1.3cm,
      fill: rgb("f4dce2"), stroke: 1pt + rgb("a13a68"))[#align(center + horizon)[obstacle]]]
    #place(dx: 1.4cm, dy: 3.5cm)[start]
    #place(dx: 11.4cm, dy: 0.7cm)[goal]
    #place(dx: 2.7cm, dy: 3.4cm)[#line(end: (4.1cm, -0.9cm), stroke: 1.8pt + rgb("16324f"))]
    #place(dx: 6.8cm, dy: 2.5cm)[#line(end: (4.7cm, -1.2cm), stroke: 1.8pt + rgb("16324f"))]
    #place(dx: 2.0cm, dy: 2.4cm)[room 1]
    #place(dx: 8.6cm, dy: 1.4cm)[room 2]
    #place(dx: 6.2cm, dy: 3.5cm)[switch in overlap]
  ]
)

*How can a room be constructed?* Start with a collision-free skeleton segment.
For an ellipsoidal seed $cal(E)={c+L u : norm(u)<=1}$, a candidate separating
half-space $a^T x<=b$ contains the seed exactly when
$ a^T c + norm(L^T a) <= b. $
This follows by maximizing $a^T(c+L u)$ over the unit ball and using
Cauchy–Schwarz. Intersect separating half-spaces to form a room, ensuring each
obstacle is excluded and the skeleton segment is retained. This explains the
geometry of ellipsoid-guided decomposition; it is not pseudocode for Liu's routine.

Excluding a finite set of point-cloud samples does *not* prove that unsampled
surfaces are absent. Occupied voxels, obstacle extents, unknown-space policy, and
sensor uncertainty must be handled before declaring $cal(P)_i subset.eq cal(F)$.

= What exactly does “dynamically feasible” buy us?

In the ideal rigid-body model, quadrotor position and yaw are flat outputs.
With upward world axis $e_3$ and positive thrust along body axis $b_3$,
$ m p^((2)) = f b_3 - m g e_3, quad
  f = m norm(p^((2))+g e_3), quad
  b_3 = frac(p^((2))+g e_3, norm(p^((2))+g e_3)). $
Thus acceleration determines thrust magnitude and tilt; yaw completes the
attitude construction away from singularities. Jerk influences angular velocity,
and snap influences angular acceleration and torque. This motivates minimizing
snap, rather than just shortening the path.

But smoothness is not an actuator certificate. A polynomial may have tiny snap
while requiring too much constant acceleration. Bounds on speed and acceleration
are useful planning proxies; motor limits, thrust lower bounds, body rates, and
tracking errors require additional checks. The normalized thrust direction is
undefined when $p^((2))+g e_3=0$. Differential flatness does not remove that singularity.

#pagebreak()
= Why does minimum snap become a QP?

For fixed duration $T_i>0$, write a vector-valued polynomial piece
$ p_i(t)=sum_(k=0)^n c_(i,k) t^k, quad 0<=t<=T_i. $
Stack all coefficients and coordinates in $c$. Use the cost
$ J=sum_i integral_0^(T_i) norm(p_i^((4))(t))^2 dif t = c^T Q c. $
For one coordinate on one segment, its matrix entries, indexed from zero, are
$ Q_(k ell) = cases(
  frac(k!, (k-4)!) frac(ell!, (ell-4)!) frac(T_i^(k+ell-7), k+ell-7) & k>=4 " and " ell>=4,
  0 & "otherwise".
) $
Derivation: differentiate $t^k$ four times, multiply the two resulting monomials,
and integrate $t^(k+ell-8)$. Because $c^T Q c$ is an integral of a squared norm,
$Q$ is positive semidefinite. It need not be positive definite: cubic or lower
motions have zero snap. Uniqueness depends on the remaining constraints removing
the null directions, not on the word “QP.”

Endpoint conditions and continuity through jerk are linear equalities:
$ p_1^((r))(0)=s_r, quad p_M^((r))(T_M)=g_r, quad r=0,1,2,3, $
$ p_i^((r))(T_i)=p_(i+1)^((r))(0), quad r=0,1,2,3. $
A degree-seven piece has eight coefficients per coordinate and can satisfy eight
endpoint position/velocity/acceleration/jerk conditions. Additional free variables
and multiple pieces allow optimization subject to corridor inequalities.

For a fixed time sample $t_j$, the corridor constraint
$ A_i p_i(t_j)<=b_i $
is linear in $c$. Stacking such constraints gives the familiar finite problem
$ min_c c^T Q c quad "subject to" quad E c=d, quad G c<=h. $
Coupling all coordinates in $A_i$ matters: a tilted face cannot in general be
enforced by solving three independent position problems.

#insight[The hidden qualification is time. “Inside the room at the sample times”
does not imply “inside the room between the samples.” A numerical optimizer can
solve the discretized QP perfectly while the continuous trajectory collides.]

#pagebreak()
= How do we keep the whole curve in the room?

Here is a small counterexample. Consider a single face $x<=1$ and
$ x(t)=0.8+1.2t(1-t), quad 0<=t<=1. $
Both endpoints have $x=0.8$, safely inside, but the midpoint has $x=1.1$,
outside. Adding more samples reduces gaps without turning a finite sample test
into a mathematical certificate. One exact check for a given polynomial is to
maximize every scalar face residual $a^T p_i(t)-b$ over the interval: evaluate
the endpoints and all real roots of $a^T dot(p)_i(t)=0$ in the interval.
Root isolation and numerical tolerances matter near tangencies.

*A sufficient linear certificate (teaching alternative).* Express a piece in
the Bernstein basis using normalized time $s=t/T_i$:
$ p_i(s)=sum_(k=0)^n B_k^n(s) q_(i,k), quad
  B_k^n(s)=binom(n,k) s^k (1-s)^(n-k). $
For $s in [0,1]$, these basis functions are nonnegative and sum to one. Hence
the curve lies in the convex hull of its control points. For each face,
$ A_i q_(i,k)<=b_i " for all " k
  quad ==> quad A_i p_i(s)<=b_i " for all " s in [0,1]. $
This is a finite set of linear inequalities and therefore preserves the QP.
The control points are generally *not* points on the curve. Containing them is
sufficient but not necessary; a curve may be safe even if one control point is
outside the room. Subdivision can reduce this conservatism without changing the curve.

In the counterexample, the quadratic control points are $(0.8,1.4,0.8)$, so the
certificate correctly rejects it. For the genuinely safe curve
$x(t)=0.8+0.6t(1-t)$, the maximum is $0.95$, but its control points are
$(0.8,1.1,0.8)$: the unsplit sufficient test rejects this one too. Split at
$t=1/2$; the two control polygons become $(0.8,0.95,0.95)$ and
$(0.95,0.95,0.8)$ and both certify safety. This separates an unsafe trajectory
from a safe trajectory that merely defeats a conservative certificate.

Velocity control points are $n(q_(i,k+1)-q_(i,k))/T_i$. Acceleration control
points are $n(n-1)(q_(i,k+2)-2q_(i,k+1)+q_(i,k))/T_i^2$.
Componentwise bounds on these control points certify corresponding derivative
bounds throughout the segment. A Euclidean norm bound is convex but is generally
a second-order-cone constraint, not a linear QP constraint. For a linear sufficient
speed bound of $v_max$, impose each component's magnitude at most
$v_max/sqrt(3)$ in 3-D; using $v_max$ per component permits speed up to
$sqrt(3) v_max$.

#pagebreak()
= Timing: the same curve can be impossible or easy

Write $p(t)=r(t/T)$ for a fixed geometric shape. Then
$ p^((r))(t)=T^(-r) r^((r))(t/T), quad
  J_"snap"(T)=T^(-7) integral_0^1 norm(r^((4))(s))^2 dif s. $
The factor $T^(-8)$ from squaring four derivatives combines with $dif t=T dif s$.
Doubling duration divides speed by 2, acceleration by 4, and snap cost by 128.
This is why minimizing snap with free duration and no time penalty encourages
arbitrarily slow flight. Fixed times give the QP; choosing times is an outer
problem and generally destroys joint convexity. Uniform time stretching also
changes boundary velocities, so it cannot simply preserve a prescribed nonzero
initial velocity during replanning.

*Worked example, independent of the paper.* Travel a straight distance $L$ from
rest to rest, with acceleration and jerk zero at both ends. A single degree-seven
minimum-snap piece is
$ p(t)=L sigma(t/T), quad
  sigma(s)=35s^4-84s^5+70s^6-20s^7. $
The endpoint constraints uniquely fix its coefficients. Its derivative is
$sigma'(s)=140s^3(1-s)^3$, whose maximum occurs at $s=1/2$:
$ v_"peak"=frac(35,16) frac(L,T). $
The extrema of acceleration occur at $s=(5 plus.minus sqrt(5))/10$, giving
$ a_"peak"=frac(84 sqrt(5),25) frac(L,T^2), quad
  J_"snap"=100800 frac(L^2,T^7). $
For $L=4$ m, speed limit 3 m/s, and acceleration limit 4 m/s²,
$ T >= max(35 L/(16 times 3), sqrt(84 sqrt(5) L/(25 times 4)))
  = max(2.917,2.741) " s" = 2.917 " s". $
At $T=2$ s, peak speed is 4.375 m/s and peak acceleration is about 7.513 m/s²;
at $T=3$ s, they are 2.917 m/s and 3.339 m/s². Same line, different feasibility.
These limits certify only the stated translational model, not a particular aircraft.

*Geometric margin is a different knob.* If a corridor was built for a point robot,
then a spherical body plus tracking-error ball of combined radius $rho$ requires
$ a_j^T p(t) <= b_j-rho norm(a_j). $
This is the support function of a ball. It works for non-unit normals too:
the face $2x<=4$ with $rho=0.3$ becomes $2x<=3.4$, hence $x<=1.7$.
Shrinking by just 0.3 in the right-hand side would be wrong. Do not shrink again
if the same body and error margin were already included in configuration space.

#pagebreak()
= Replan without forgetting the part already in flight

Liu et al.'s abstract describes a finite local planning footprint and repeated
trajectory updates as sensor information arrives. It reports replanning times
between 50 and 300 ms for a large cluttered map; this is a reported result, not a
worst-case real-time bound or a guarantee on this machine.

At a planned handoff time, the new curve should match the state and derivatives
of the reference that will actually be executed then—not blindly restart at the
state measured before optimization began. A 0.3 s delay at 4 m/s moves a vehicle
1.2 m before any braking. A simple one-dimensional stopping estimate is
$ d_"visible" >= v tau + v^2/(2 a_"brake") + d_"margin". $
At 4 m/s with 0.3 s latency and 4 m/s² braking, the first two terms already total
3.2 m. This calculation assumes immediate constant deceleration after latency;
jerk limits and estimation uncertainty require more room. It is a teaching
diagnostic, not Liu's replanning rule.

An engineering implementation must decide what happens if the next QP is
infeasible, misses its deadline, or discovers an obstacle on the old trajectory.
Executing a verified safe stopping continuation is stronger than merely hoping
the next solve succeeds. Nonempty room overlaps alone do not establish recursive
feasibility, especially with nonzero velocity, short durations, and limited sensing.

= What the corridor guarantees—and what it does not

#table(
  columns: (1fr, 1.65fr), inset: 7pt, stroke: 0.4pt + rgb("d8dee7"),
  [*Established condition*], [*Consequence and limitation*],
  [Every room lies in configuration-space free space],
  [A continuously contained trajectory is collision-free in that map, not necessarily in an uncertain or newly changed world.],
  [Fixed room assignment and positive segment times],
  [Squared-derivative cost plus linear constraints gives a convex QP, not a globally optimal route or time allocation.],
  [Continuous-time containment certificate],
  [Closes the gaps between time samples; finite sampling by itself does not.],
  [Derivative limits and a valid flatness reconstruction],
  [Supports dynamic feasibility under the stated model; smoothness alone does not certify thrust, torque, or tracking.],
)

*Try explaining it without the notation.* Search chooses which way around the
obstacles; rooms turn that choice into linear boundaries; polynomial optimization
chooses a smooth timed motion; containment certification closes the between-sample
gap; execution and replanning keep the certificate relevant to a moving robot.
If one layer is missing, the others do not silently provide it.

*Two checks for understanding.* (1) Why can overlapping rooms admit a geometric
route but no feasible trajectory with a prescribed large initial velocity?
(2) Why does increasing duration reduce snap yet fail to repair a corridor that
intersects an unmodelled wall? The first is a state-and-time constraint; the second
is a false geometric premise. Neither is an optimizer bug.

#bibliography("refs.bib", style: "ieee")
