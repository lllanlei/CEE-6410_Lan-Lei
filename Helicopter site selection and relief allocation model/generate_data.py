import numpy as np

depots = {"d1": (10, 25), "d2": (10, 75), "d3": (15, 125), "d4": (60, 8), "d5": (60, 145)}
sites = {"h1": (45, 45), "h2": (45, 100), "h3": (80, 70), "h4": (85, 125),
         "h5": (95, 25), "h6": (125, 95), "h7": (135, 50), "h8": (150, 130)}
comms = {"c1": (96.5, 96.4), "c2": (131.1, 60.0), "c3": (117.6, 116.7), "c4": (183.6, 33.9),
         "c5": (153.3, 50.3), "c6": (191.0, 134.2), "c7": (151.3, 111.6), "c8": (108.3, 40.6),
         "c9": (154.6, 11.7), "c10": (100.1, 128.1), "c11": (170.7, 91.9), "c12": (116.4, 137.8),
         "c13": (183.1, 53.1), "c14": (102.3, 76.6), "c15": (131.4, 101.2), "c16": (75.2, 117.2),
         "c17": (135.0, 22.6), "c18": (82.0, 58.4), "c19": (167.9, 139.4), "c20": (76.5, 91.6)}
demand = {"c1": 45.2, "c2": 26.6, "c3": 29.4, "c4": 31.3, "c5": 25.6, "c6": 29.7, "c7": 30.0,
          "c8": 43.4, "c9": 18.7, "c10": 44.6, "c11": 13.2, "c12": 13.9, "c13": 16.7, "c14": 45.6,
          "c15": 16.3, "c16": 39.1, "c17": 30.5, "c18": 32.8, "c19": 9.3, "c20": 33.7}

supply = {}
for i in depots:
    supply[i] = round(1.3 * sum(demand.values()) / 5, 1)

deadlines = [11, 12, 14, 16, 20, 24]
truck_cost = 0.25
wind = 1.4
road_cap = 200.0
site_road_cap = 150.0
dispatch = 6.0
truck_speed = 20.0
site_cost = 200000.0
heli_cost = 4000.0
payload = 3.0
site_cap = 50
heli_speed = 220.0
transfer = 1.0
cut = {"low": ["c2", "c12"],
       "med": ["c2", "c12", "c5", "c9", "c15", "c17"],
       "high": ["c2", "c12", "c5", "c9", "c15", "c17", "c4", "c7", "c11", "c13"]}


def distance(a, b):
    return float(np.hypot(a[0] - b[0], a[1] - b[1]))


dij, tij, dik, tik, tH, cH = {}, {}, {}, {}, {}, {}
for i in depots:
    for j in comms:
        d = round(wind * distance(depots[i], comms[j]), 1)
        dij[i + "," + j] = d
        tij[i + "," + j] = round(dispatch + d / truck_speed, 2)
    for k in sites:
        d = round(wind * distance(depots[i], sites[k]), 1)
        dik[i + "," + k] = d
        tik[i + "," + k] = round(dispatch + d / truck_speed, 2)
for k in sites:
    for j in comms:
        d = round(distance(sites[k], comms[j]), 1)
        tH[k + "," + j] = round(d / heli_speed, 3)
        cH[k + "," + j] = round(heli_cost * 2 * d / heli_speed, 1)

f = open("data.csv", "w")
f.write("* name,index1,index2,value\n")
for t in deadlines:
    f.write("T,T" + str(t) + ",na," + str(t) + "\n")
for j in comms:
    f.write("D," + j + ",na," + str(demand[j]) + "\n")
for i in depots:
    f.write("S," + i + ",na," + str(supply[i]) + "\n")
for k in sites:
    f.write("F," + k + ",na," + str(site_cost) + "\n")
    f.write("N," + k + ",na," + str(site_cap) + "\n")
for route in dij:
    f.write("dij," + route + "," + str(dij[route]) + "\n")
for route in dik:
    f.write("dik," + route + "," + str(dik[route]) + "\n")
for route in tij:
    f.write("tij," + route + "," + str(tij[route]) + "\n")
for route in tik:
    f.write("tik," + route + "," + str(tik[route]) + "\n")
for route in tH:
    f.write("tH," + route + "," + str(tH[route]) + "\n")
for route in cH:
    f.write("cH," + route + "," + str(cH[route]) + "\n")
for lv in cut:
    for j in cut[lv]:
        f.write("cut," + lv + "," + j + ",1\n")
f.write("cR,na,na," + str(truck_cost) + "\n")
f.write("Q,na,na," + str(payload) + "\n")
f.write("h,na,na," + str(transfer) + "\n")
f.write("Cij,na,na," + str(road_cap) + "\n")
f.write("Cik,na,na," + str(site_road_cap) + "\n")
f.close()
