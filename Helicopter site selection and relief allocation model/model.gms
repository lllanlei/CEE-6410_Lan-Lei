$title Helicopter Site Selection and Multimodal Relief Allocation

SETS
    I      'supply depots'                    /i1*i3/
    J      'affected communities'             /j1*j10/
    K      'candidate helicopter sites'       /k1*k4/
    lv     'level of road damage'             /low, med, high/
    tau    'delivery deadline (h)'            /11, 16, 24/;

PARAMETERS
    a(i,j)     '1 if truck route i to j arrives before the deadline'
    b(i,k,j)   '1 if route i to k to j by truck and helicopter arrives before the deadline'
    cH         'helicopter transport cost ($ per ton-km)'
    cR         'truck transport cost ($ per ton-km)'      /0.25/
    d(j)       'relief demand of community j (ton)'
    / j1  40
      j2  25
      j3  30
      j4  35
      j5  30
      j6  28
      j7  40
      j8  45
      j9  38
      j10 30 /
    f(k)       'cost to develop site k ($)'
    lij(i,j)   'road distance from depot i to community j (km)'
    / i1.j1 105, i1.j2 155, i1.j3 200, i1.j4 231, i1.j5 203, i1.j6 245, i1.j7 259, i1.j8 198, i1.j9  91, i1.j10 276
      i2.j1  97, i2.j2 203, i2.j3 208, i2.j4 257, i2.j5 144, i2.j6 210, i2.j7 247, i2.j8 185, i2.j9 150, i2.j10 229
      i3.j1  92, i3.j2 194, i3.j3 169, i3.j4 223, i3.j5  70, i3.j6 143, i3.j7 188, i3.j8 136, i3.j9 162, i3.j10 154 /
    lik(i,k)   'road distance from depot i to site k (km)'
    / i1.k1  63, i1.k2 113, i1.k3 169, i1.k4 202
      i2.k1 101, i2.k2  58, i2.k3 194, i2.k4 168
      i3.k1 127, i3.k2  58, i3.k3 171, i3.k4 107 /
    lkj(k,j)   'flight distance from site k to community j (km)'
    / k1.j1  32, k1.j2  78, k1.j3 100, k1.j4 127, k1.j5 104, k1.j6 130, k1.j7 141, k1.j8  97, k1.j9  35, k1.j10 153
      k2.j1  32, k2.j2 110, k2.j3 108, k2.j4 143, k2.j5  69, k2.j6 112, k2.j7 135, k2.j8  91, k2.j9  79, k2.j10 128
      k3.j1  69, k3.j2  27, k3.j3  28, k3.j4  46, k3.j5  97, k3.j6  85, k3.j7  74, k3.j8  46, k3.j9  57, k3.j10 112
      k4.j1  69, k4.j2  96, k4.j3  54, k4.j4  92, k4.j5  32, k4.j6  32, k4.j7  59, k4.j8  27, k4.j9 101, k4.j10  53 /
    n(k)       'maximum relief site k can handle (ton)'
    o(i,j)     '1 if road i to j is open after the disaster'
    s(i)       'relief available at depot i (ton)'
    tij(i,j)   'truck travel time depot to community (h)'
    tik(i,k)   'truck travel time depot to site (h)'
    tkj(k,j)   'one-way flight time site to community (h)'
    uij        'road capacity depot to community (ton)'   /200/
    uik        'road capacity depot to site (ton)'        /150/
    cut(lv,j)  '1 if community j is cut off from roads at damage level lv'
    / low.j3   1
      med.j3   1
      med.j4   1
      med.j6   1
      high.j3  1
      high.j4  1
      high.j6  1
      high.j7  1
      high.j10 1 /;

cH       = 4000*2/220/3;
f(k)     = 200000;
n(k)     = 150;
s(i)     = 147.8;
tij(i,j) = 6 + lij(i,j)/20;
tik(i,k) = 6 + lik(i,k)/20;
tkj(k,j)  = lkj(k,j)/220;

POSITIVE VARIABLES
    X(i,j)     'relief sent by truck directly from depot i to community j (ton)'
    Y(i,k,j)   'relief sent by truck from depot i to site k, then by helicopter to community j (ton)';
BINARY VARIABLES
    Z(k)       '1 if helicopter site k is developed';
VARIABLES
    TC         'total cost ($)';
EQUATIONS
    OBJ                
    Supply(i)          
    Demand(j)         
    OpenRoad(i,j)     
    Built(k,j)        
    OnTimeRoad(i,j)   
    OnTimeHeli(i,k,j)  
    RoadCap(i,j)       
    RoadSite(i,k)      
    SiteCap(k);

OBJ..  TC =e= sum(k, f(k)*Z(k)) + sum((i,j), cR*lij(i,j)*X(i,j))
              + sum((i,k,j), (cR*lik(i,k) + cH*lkj(k,j))*Y(i,k,j));

Supply(i)..  sum(j, X(i,j)) + sum((k,j), Y(i,k,j)) =l= s(i);

Demand(j)..  sum(i, X(i,j)) + sum((i,k), Y(i,k,j)) =g= d(j);

OpenRoad(i,j)..  X(i,j) =l= d(j)*o(i,j);

Built(k,j)..  sum(i, Y(i,k,j)) =l= d(j)*Z(k);

OnTimeRoad(i,j)..  X(i,j) =l= d(j)*a(i,j);

OnTimeHeli(i,k,j)..  Y(i,k,j) =l= d(j)*b(i,k,j);

RoadCap(i,j)..  X(i,j) =l= uij;

RoadSite(i,k)..  sum(j, Y(i,k,j)) =l= uik;

SiteCap(k)..  sum((i,j), Y(i,k,j)) =l= n(k)*Z(k);

MODEL Relief /ALL/;

Relief.optcr = 0;

PARAMETER result(lv,tau,*) 'results of each case: share sent by helicopter (%), costs ($), capacity used at each site (%)';

LOOP((lv,tau),
    o(i,j) = 1 - cut(lv,j);
    a(i,j) = 1$(tij(i,j) <= tau.val);
    b(i,k,j) = 1$(tik(i,k) + tkj(k,j) <= tau.val);

    SOLVE Relief USING MIP MINIMIZING TC;

    result(lv,tau,k)            = 100*sum((i,j), Y.l(i,k,j))/n(k);
    result(lv,tau,'heli share') = 100*sum((i,k,j), Y.l(i,k,j))/sum(j, d(j));
    result(lv,tau,'total cost') = TC.l;
    result(lv,tau,'site cost')  = sum(k, f(k)*Z.l(k));
    result(lv,tau,'truck cost') = sum((i,j), cR*lij(i,j)*X.l(i,j)) + sum((i,k,j), cR*lik(i,k)*Y.l(i,k,j));
    result(lv,tau,'heli cost')  = sum((i,k,j), cH*lkj(k,j)*Y.l(i,k,j));

    DISPLAY X.l, Y.l;
);

OPTION result:2:2:1;
DISPLAY result;