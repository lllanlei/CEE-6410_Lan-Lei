$title Helicopter Site Selection and Multimodal Relief Allocation

SETS
    i      'supply depots'                    /d1*d3/
    k      'candidate helicopter sites'       /h1*h4/
    j      'affected communities'             /c1*c10/
    lv     'level of road damage'             /low, med, high/
    tt     'delivery deadline cases'          /T11, T16, T24/;

PARAMETERS
    Tval(tt)  'delivery deadline (h)'
    / T11  11
      T16  16
      T24  24 /

    D(j)  'relief demand of community j (ton)'
    / c1  40
      c2  25
      c3  30
      c4  35
      c5  30
      c6  28
      c7  40
      c8  45
      c9  38
      c10 30 /

    cut(lv,j)  '1 if community j is cut off from roads at damage level lv'
    / low.c3   1
      med.c3   1
      med.c4   1
      med.c6   1
      high.c3  1
      high.c4  1
      high.c6  1
      high.c7  1
      high.c10 1 /;

TABLE dij(i,j)  'road distance from depot i to community j (km)'
            c1    c2    c3    c4    c5    c6    c7    c8    c9   c10
    d1     105   155   200   231   203   245   259   198    91   276
    d2      97   203   208   257   144   210   247   185   150   229
    d3      92   194   169   223    70   143   188   136   162   154;

TABLE dik(i,k)  'road distance from depot i to site k (km)'
            h1    h2    h3    h4
    d1      63   113   169   202
    d2     101    58   194   168
    d3     127    58   171   107;

TABLE fkj(k,j)  'flight distance from site k to community j (km)'
            c1    c2    c3    c4    c5    c6    c7    c8    c9   c10
    h1      32    78   100   127   104   130   141    97    35   153
    h2      32   110   108   143    69   112   135    91    79   128
    h3      69    27    28    46    97    85    74    46    57   112
    h4      69    96    54    92    32    32    59    27   101    53;

SCALARS
    cR     'truck transport cost ($ per ton-km)'      /0.25/
    Q      'helicopter payload (ton)'                 /3/
    h      'transfer time at a site (h)'              /1/
    Cij    'road capacity depot to community (ton)'   /200/
    Cik    'road capacity depot to site (ton)'        /150/
    T      'delivery deadline of the current case (h)';

PARAMETERS
    S(i)       'relief available at depot i (ton)'
    F(k)       'cost to develop site k ($)'
    N(k)       'maximum relief site k can handle (ton)'
    tij(i,j)   'truck travel time depot to community (h)'
    tik(i,k)   'truck travel time depot to site (h)'
    tH(k,j)    'one-way flight time site to community (h)'
    cH(k,j)    'helicopter cost per ton from site k to community j ($ per ton)'
    o(i,j)     '1 if road i to j is open after the disaster'
    a(i,j)     '1 if truck route i to j arrives before the deadline'
    b(i,k,j)   '1 if route i to k to j by truck and helicopter arrives before the deadline';

S(i)     = 1.3*sum(j, D(j))/card(i);
F(k)     = 200000;
N(k)     = 150;
tij(i,j) = 6 + dij(i,j)/20;
tik(i,k) = 6 + dik(i,k)/20;
tH(k,j)  = fkj(k,j)/220;
cH(k,j)  = 4000*2*fkj(k,j)/220/Q;

BINARY VARIABLES
    z(k)       '1 if site k is developed';
POSITIVE VARIABLES
    x(i,j)     'relief sent by truck directly from depot i to community j (ton)'
    y(i,k,j)   'relief sent by truck from depot i to site k, then by helicopter to community j (ton)';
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

OBJ..  TC =e= sum(k, F(k)*z(k)) + sum((i,j), cR*dij(i,j)*x(i,j))
              + sum((i,k,j), (cR*dik(i,k) + cH(k,j))*y(i,k,j));

Supply(i)..  sum(j, x(i,j)) + sum((k,j), y(i,k,j)) =l= S(i);

Demand(j)..  sum(i, x(i,j)) + sum((i,k), y(i,k,j)) =g= D(j);

OpenRoad(i,j)..  x(i,j) =l= D(j)*o(i,j);

Built(k,j)..  sum(i, y(i,k,j)) =l= D(j)*z(k);

OnTimeRoad(i,j)..  x(i,j) =l= D(j)*a(i,j);

OnTimeHeli(i,k,j)..  y(i,k,j) =l= D(j)*b(i,k,j);

RoadCap(i,j)..  x(i,j) =l= Cij;

RoadSite(i,k)..  sum(j, y(i,k,j)) =l= Cik;

SiteCap(k)..  sum((i,j), y(i,k,j)) =l= N(k)*z(k);

MODEL Relief /ALL/;

Relief.optcr = 0;

SCALARS
    siteCost   
    truckCost  
    heliCost  
    nSites     
    heliTons   'relief sent by helicopter (ton)'
    totalTons  'total demand (ton)'
    maxuse     'highest share of capacity used at a developed site'
    siteBuilt  '1 if the current site is developed'
    siteTons   'relief flown from the current site (ton)';

FILE res /results.csv/; res.pc = 5; res.lw = 0; res.nw = 0; res.nd = 0;
FILE fs /sites.csv/;   fs.pc = 5;  fs.lw = 0;  fs.nw = 0;  fs.nd = 0;
FILE ff /flows.csv/;   ff.pc = 5;  ff.lw = 0;  ff.nw = 0;  ff.nd = 0;

PUT res 'level', 'deadline', 'total_cost', 'site_cost', 'truck_cost', 'heli_cost', 'n_sites', 'heli_tons', 'total_tons', 'max_site_use' /;
PUT fs 'level', 'deadline', 'site', 'built', 'heli_tons', 'capacity' /;
PUT ff 'level', 'deadline', 'mode', 'depot', 'site', 'community', 'tons' /;

LOOP((lv,tt),
    T = Tval(tt);
    o(i,j) = 1 - cut(lv,j);
    a(i,j) = 1$(tij(i,j) <= T);
    b(i,k,j) = 1$(tik(i,k) + h + tH(k,j) <= T);

    SOLVE Relief USING MIP MINIMIZING TC;

    siteCost  = sum(k, F(k)*z.l(k));
    truckCost = sum((i,j), cR*dij(i,j)*x.l(i,j)) + sum((i,k,j), cR*dik(i,k)*y.l(i,k,j));
    heliCost  = sum((i,k,j), cH(k,j)*y.l(i,k,j));
    nSites    = sum(k, round(z.l(k)));
    heliTons  = sum((i,k,j), y.l(i,k,j));
    totalTons = sum(j, D(j));
    maxuse    = 0;
    maxuse$(nSites > 0) = smax(k$(z.l(k) > 0.5), sum((i,j), y.l(i,k,j))/N(k));

    PUT res lv.tl, Tval(tt), TC.l, siteCost, truckCost, heliCost, nSites, heliTons:0:1, totalTons:0:1, maxuse:0:3 /;

    LOOP(k,
        siteBuilt = round(z.l(k));
        siteTons  = sum((i,j), y.l(i,k,j));
        PUT fs lv.tl, Tval(tt), k.tl, siteBuilt, siteTons:0:1, N(k) /;
    );

    LOOP((i,j)$(x.l(i,j) > 1e-6),
        PUT ff lv.tl, Tval(tt), 'road', i.tl, '-', j.tl, x.l(i,j):0:3 /;
    );

    LOOP((i,k,j)$(y.l(i,k,j) > 1e-6),
        PUT ff lv.tl, Tval(tt), 'heli', i.tl, k.tl, j.tl, y.l(i,k,j):0:3 /;
    );
);
