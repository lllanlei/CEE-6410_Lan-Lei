$title Helicopter Site Selection and Multimodal Relief Allocation

$ontext
This mixed-integer linear program decides which candidate helicopter sites
to develop and how to split relief between direct truck delivery and truck
plus helicopter delivery, so that every affected community receives its 
demand before a delivery deadline at the lowest total cost.

The model is applied to a synthetic mountain region with 3 supply depots,
4 candidate helicopter sites, and 10 communities. It solves 15 cases that
combine 5 delivery deadlines (11, 13, 15, 17, and 24 hours) with 3 levels
of road damage (low, medium, and high).
The demand, distance, and cut-off community tables are read from
input.xlsx.

Author: Lan Lei, Utah State University
Date:   December 12, 2026
$offtext

SETS
    I      'Set of supply depots, index i'                 /i1*i3/
    J      'Set of affected communities, index j'          /j1*j10/
    K      'Set of candidate helicopter sites, index k'    /k1*k4/
    lv     'level of road damage'                          /low, med, high/
    tau    'Delivery deadline, same for all communities (h)' /11, 13, 15, 17, 24/;

PARAMETERS
    aH(i,k,j)  '=1 if tik + tkj <= tau; 0 otherwise'
    aR(i,j)    '=1 if tij <= tau; 0 otherwise'
    cH         'Helicopter transport cost ($ per ton-km)'
    cR         'Truck transport cost ($ per ton-km)'      /0.25/
    cS         'Cost to develop (prepare) a helicopter site ($)' /200000/
    capRij     'Road capacity on depot to community routes (ton)' /200/
    capRik     'Road capacity on depot to site routes (ton)'      /150/
    capS       'Maximum relief a site can handle (ton)'          /150/
    d(j)       'Relief demand of community j (ton)'
    lij(i,j)   'Road distance depot to community (km)'
    lik(i,k)   'Road distance depot to site (km)'
    lkj(k,j)   'Flight distance site to community (km)'
    o(i,j)     '=1 if road i to j is open after the disaster; 0 otherwise'
    s          'Relief available at each depot (ton)'            /147.8/
    tij(i,j)   'Truck travel time depot to community (h)'
    tik(i,k)   'Truck travel time depot to site (h)'
    tkj(k,j)   'One-way flight time site to community (h)'
    cut(lv,j)  '1 if community j is cut off from roads at damage level lv'
    result(lv,tau,*) 'results of each case: capacity used at each site (%), share sent by helicopter (%), costs ($)';

$CALL GDXXRW.EXE input=input.xlsx output=input.gdx par=d rng=demand!A2:B11 Rdim=1 par=lij rng=road_ij!A1 Rdim=1 Cdim=1 par=lik rng=road_ik!A1 Rdim=1 Cdim=1 par=lkj rng=flight_kj!A1 Rdim=1 Cdim=1 par=cut rng=cutoff!A1 Rdim=1 Cdim=1
$GDXIN input.gdx
$LOAD d
$LOAD lij
$LOAD lik
$LOAD lkj
$LOAD cut
$GDXIN

cH       = 4000*2/220/3;
tij(i,j) = 6 + lij(i,j)/20;
tik(i,k) = 6 + lik(i,k)/20;
tkj(k,j)  = lkj(k,j)/220;

POSITIVE VARIABLES
    X(i,j)     'Decision: relief sent by truck directly from depot i to community j (ton)'
    Y(i,k,j)   'Decision: relief sent by truck from i to site k, then by helicopter to j (ton)';
BINARY VARIABLES
    Z(k)       'Decision: 1 if helicopter site k is developed, 0 otherwise';
VARIABLES
    TC         'Total cost ($)';
EQUATIONS
    OBJ                'Total cost ($): the objective function (1) minimizes the total cost of the relief plan'
    Supply(i)          'Depot supply (ton): a depot cannot send out more relief than it has in stock'
    Demand(j)          'Meet all demand (ton): every community must get all the relief it needs'
    OpenRoad(i,j)      'Open roads only (ton): trucks can drive directly to a community only if the road is not blocked by the disaster'
    Built(k,j)         'Built sites only (ton): helicopters can only fly from sites that have been built'
    OnTimeRoad(i,j)    'On-time delivery (ton): relief can only be sent on a route, by road or by helicopter, that reaches the community before its deadline'
    OnTimeHeli(i,k,j)  'On-time delivery (ton): relief can only be sent on a route, by road or by helicopter, that reaches the community before its deadline'
    RoadCap(i,j)       'Road capacity (ton): the relief carried on a road cannot be more than the road can handle'
    RoadSite(i,k)      'Road capacity (ton): the relief carried on a road cannot be more than the road can handle'
    SiteCap(k)         'Site capacity (ton): each built site can only handle a certain amount of relief, and a site that is not built handles none';

OBJ..  TC =e= sum(k, cS*Z(k)) + sum((i,j), cR*lij(i,j)*X(i,j))
              + sum((i,k,j), (cR*lik(i,k) + cH*lkj(k,j))*Y(i,k,j));

Supply(i)..  sum(j, X(i,j)) + sum((k,j), Y(i,k,j)) =l= s;

Demand(j)..  sum(i, X(i,j)) + sum((i,k), Y(i,k,j)) =g= d(j);

OpenRoad(i,j)..  X(i,j) =l= d(j)*o(i,j);

Built(k,j)..  sum(i, Y(i,k,j)) =l= d(j)*Z(k);

OnTimeRoad(i,j)..  X(i,j) =l= d(j)*aR(i,j);

OnTimeHeli(i,k,j)..  Y(i,k,j) =l= d(j)*aH(i,k,j);

RoadCap(i,j)..  X(i,j) =l= capRij;

RoadSite(i,k)..  sum(j, Y(i,k,j)) =l= capRik;

SiteCap(k)..  sum((i,j), Y(i,k,j)) =l= capS*Z(k);

MODEL Relief /ALL/;

Relief.optcr = 0;

LOOP((lv,tau),
    o(i,j) = 1 - cut(lv,j);
    aR(i,j) = 1$(tij(i,j) <= tau.val);
    aH(i,k,j) = 1$(tik(i,k) + tkj(k,j) <= tau.val);

    SOLVE Relief USING MIP MINIMIZING TC;

    result(lv,tau,k)            = 100*sum((i,j), Y.l(i,k,j))/capS;
    result(lv,tau,'heli share') = 100*sum((i,k,j), Y.l(i,k,j))/sum(j, d(j));
    result(lv,tau,'total cost') = TC.l;
    result(lv,tau,'site cost')  = sum(k, cS*Z.l(k));
    result(lv,tau,'truck cost') = sum((i,j), cR*lij(i,j)*X.l(i,j)) + sum((i,k,j), cR*lik(i,k)*Y.l(i,k,j));
    result(lv,tau,'heli cost')  = sum((i,k,j), cH*lkj(k,j)*Y.l(i,k,j));

    DISPLAY X.l, Y.l;
);

OPTION result:2:2:1;
DISPLAY result;

EXECUTE_UNLOAD 'results.gdx', result;
EXECUTE 'GDXXRW.EXE results.gdx output=results.xlsx par=result rng=result!A1 Rdim=2 Cdim=1';