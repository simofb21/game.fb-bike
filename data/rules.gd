extends RefCounted
const DURATION=[0.,7.,9.,5.,8.]
const WEIGHTS=[52,20,12,10,6]
const GEL_WATTS=125.
const COST=[1.,1.,.24,.56,.8]
const WATER=20
const GEL_ENERGY=18
const CRUISE_WATTS=245.
const CLIMB_WATTS=320.
const MAX_TIME_SCALE=2.75
const PROGRESSION_SECONDS=180.
const MAX_SCROLL=35.
const DANGER_SCALE=1.12
const CRONO_BIKE=9
const TOP_EQUIPMENT=[CRONO_BIKE,4,5,4,15]
const SPEED=40.
const MAX_SPEED=82.
const FLAT_LIMIT=50.
const MILE=[1,5,10,25,50,65,80,100,120]
const CRONO_HELMET=4
const GLASSES=["@prescription","Deka","Sutor","Icons","K"]
const GLASSES_PRICES=[0,100,200,350,500]
const CATEGORY=["@bikes","@wheels","@shoes","@helmets","@kits"]
const NAMES=[
["Acciaio","Alluminio","Endurance","Aero","Climb","Y","Ostrica","V5","SL","Da Crono"],
["@light","@low_profile","@deep_section","@light_aero","@elite"],
["@white","@black","@two_tone","@grey","@laces","@dial"],
["@classic","Aero","@climb","@vented","@time_trial"],
["Classic Black","Alpine White","Italian Racing","Midnight Blue","Forest Green","Carbon Red","Golden Edition","Ocean Blue","Sunset Orange","Mountain Pro","Winter Black","Winter Alpine","Aero White","Aero Black","Time Trial Red","Time Trial Silver","Gravel Olive","Endurance Blue","Heritage Edition","FB-BIKE Factory Racing"]]
const BIKE_KM=[0,1,3,6,10,15,22,32,45,60]
const PRICES=[[0,1500,2500,4500,5000,6000,7500,9000,12000,15000],[0,300,1200,2400,4000],[0,100,150,200,300,500],[0,150,220,340,450],[0,80,-1,100,120,160,-5,180,200,220,240,260,280,300,320,350,380,420,490,-10]]
const ACCENT="0e9f6e"
const COLORS=["202336","f8fafc","159968","162758","155138","cb253b","efbb50","008ecb","ff5622","917dda","10161c","a7dcef","ffffff","252525","f53332","97aabb","696d37","2249cd","9d374a",ACCENT]
# kg, aero, economy, acceleration, handling, climbing, descending
const GEO=[[11,0,0,0,0,0,0],[9,1,1,2,2,1,0],[9,1,5,1,1,2,1],[9,7,2,2,0,0,5],[7,1,4,5,4,9,0],[8,4,2,3,7,3,1],[8,5,6,2,2,3,4],[8,6,3,7,4,4,4],[6,3,5,6,5,8,2],[9,10,3,1,-2,0,7]]
static func stats(e):
 var a=GEO[e[0]].duplicate()
 var w=e[1]
 a[0]=float(a[0])+[1.4,1.8,2.,1.5,1.3][w]
 a[1]+=[0,1,4,3,4][w]+[0,2,0,0,3][e[3]]+KITS[e[4]][1]
 a[2]+=e[2]*.5+int(e[3] in [2,3])+KITS[e[4]][2]
 a[4]+=int(w in [0,1,4])
 return a
const TUCK_DESCENT=.0001

# Cut, aerodynamic points, economy points. Colours never enter this table.
const CUT_NAMES=["@summer","@endurance","@race","@winter","@chrono","@relaxed"]
const KITS=[
 [0,0,0],[0,0,.5],[2,1,.5],[0,.5,.5],[1,0,1.],[2,1,1.],[2,1.5,1.],
 [0,.5,1.],[0,1.,1.],[1,1.,1.5],[3,0.,1.5],[3,.5,1.5],[2,1.5,1.],
 [2,1.5,1.5],[4,2.,1.],[4,2.5,1.],[5,0.,2.],[1,1.,2.],[5,.5,2.],[2,2.,2.]]

const PAINT_COST=25
const DESIGN_COST=50
const MOTIFS=["@plain","@bands","@checks","@lightning","@custom"]
const EMPTY_GRID="0000000000000000000000000000000000000000000000000000000000000000"
static func original(c,i):
 var base
 match c:
  0: base=COLORS[[19,1,7,12,4,9,6,14,15,10][i]]
  1: base=["a6b0bd","505565","202531","333847","524734"][i]
  2: base=["f5f4ed","161b25","f5f4ed","a6b0bd","f5f4ed","f5f4ed"][i]
  3: base=["263143","a7abb7","b63723","f1e8d2","eeeef2"][i]
  4: base="073e32" if i==0 else COLORS[i]
 return [base+"ff",ACCENT+"ff",0,EMPTY_GRID]

# Stable IDs double as translation keys. Rewards are paid once per profile.
const MISSIONS={
 "@first_km":{"metric":"best","target":1000,"reward":50,"description":"@ride_km"},
 "@coin_sprint":{"metric":"best_coins","target":50,"reward":25,"description":"@ride_pickups"},
 "@five_km":{"metric":"total","target":5000,"reward":100,"description":"@career_distance"},
 "@collector":{"metric":"collected","target":200,"reward":50,"description":"@career_pickups"},
 "@regular":{"metric":"runs","target":5,"reward":25,"description":"@finish_rides"},
 "@long_ride":{"metric":"best","target":2500,"reward":100,"description":"@ride_km"},
 "@best_4000":{"metric":"best","target":4000,"reward":200,"description":"@ride_km"},
 "@best_coins_200":{"metric":"best_coins","target":200,"reward":150,"description":"@ride_pickups"},
 "@best_bonuses_10":{"metric":"best_bonuses","target":10,"reward":125,"description":"@ride_bonuses"},
 "@danger_coins_50":{"metric":"danger_coins","target":50,"reward":175,"description":"@danger_pickups"},
 "@total_25000":{"metric":"total","target":25000,"reward":225,"description":"@career_distance"},
 "@collected_1500":{"metric":"collected","target":1500,"reward":250,"description":"@career_pickups"},
 "@best_8000":{"metric":"best","target":4200,"reward":450,"description":"@ride_km"},
 "@best_coins_500":{"metric":"best_coins","target":500,"reward":400,"description":"@ride_pickups"},
 "@best_bonuses_25":{"metric":"best_bonuses","target":25,"reward":350,"description":"@ride_bonuses"},
 "@danger_coins_300":{"metric":"danger_coins","target":300,"reward":500,"description":"@danger_pickups"},
 "@total_100000":{"metric":"total","target":50000,"reward":600,"description":"@career_distance"},
 "@collected_7500":{"metric":"collected","target":7500,"reward":650,"description":"@career_pickups"},
 "@best_15000":{"metric":"best","target":4500,"reward":1000,"description":"@ride_km"},
 "@best_coins_1200":{"metric":"best_coins","target":1200,"reward":900,"description":"@ride_pickups"},
 "@best_bonuses_50":{"metric":"best_bonuses","target":40,"reward":850,"description":"@ride_bonuses"},
 "@danger_coins_1500":{"metric":"danger_coins","target":900,"reward":1200,"description":"@danger_pickups"},
 "@total_500000":{"metric":"total","target":80000,"reward":1500,"description":"@career_distance"},
 "@collected_30000":{"metric":"collected","target":30000,"reward":1600,"description":"@career_pickups"},
 "@best_42195":{"metric":"best","target":6000,"reward":3000,"description":"@ride_km"},
 "@best_coins_3000":{"metric":"best_coins","target":3000,"reward":2400,"description":"@ride_pickups"},
 "@best_bonuses_100":{"metric":"best_bonuses","target":60,"reward":2100,"description":"@ride_bonuses"},
 "@danger_coins_6000":{"metric":"danger_coins","target":1800,"reward":2800,"description":"@danger_pickups"},
 "@total_2000000":{"metric":"total","target":120000,"reward":4000,"description":"@career_distance"},
 "@collected_100000":{"metric":"collected","target":100000,"reward":4500,"description":"@career_pickups"},
 "@runs_goal_10":{"metric":"runs","target":10,"reward":100,"description":"@finish_rides"},
 "@runs_goal_20":{"metric":"runs","target":20,"reward":200,"description":"@finish_rides"},
 "@runs_goal_35":{"metric":"runs","target":35,"reward":300,"description":"@finish_rides"},
 "@runs_goal_50":{"metric":"runs","target":50,"reward":400,"description":"@finish_rides"},
 "@runs_goal_75":{"metric":"runs","target":75,"reward":500,"description":"@finish_rides"},
 "@runs_goal_100":{"metric":"runs","target":100,"reward":600,"description":"@finish_rides"},
 "@best_goal_7000":{"metric":"best","target":7000,"reward":100,"description":"@ride_km"},
 "@best_goal_8000":{"metric":"best","target":8000,"reward":200,"description":"@ride_km"},
 "@best_goal_9000":{"metric":"best","target":9000,"reward":300,"description":"@ride_km"},
 "@best_goal_10000":{"metric":"best","target":10000,"reward":400,"description":"@ride_km"},
 "@best_goal_12500":{"metric":"best","target":12500,"reward":500,"description":"@ride_km"},
 "@best_goal_15000":{"metric":"best","target":15000,"reward":600,"description":"@ride_km"},
 "@total_goal_150000":{"metric":"total","target":150000,"reward":100,"description":"@career_distance"},
 "@total_goal_200000":{"metric":"total","target":200000,"reward":200,"description":"@career_distance"},
 "@total_goal_250000":{"metric":"total","target":250000,"reward":300,"description":"@career_distance"},
 "@total_goal_300000":{"metric":"total","target":300000,"reward":400,"description":"@career_distance"},
 "@total_goal_400000":{"metric":"total","target":400000,"reward":500,"description":"@career_distance"},
 "@total_goal_500000":{"metric":"total","target":500000,"reward":600,"description":"@career_distance"},
 "@collected_goal_1000":{"metric":"collected","target":1000,"reward":100,"description":"@career_pickups"},
 "@collected_goal_3000":{"metric":"collected","target":3000,"reward":200,"description":"@career_pickups"},
 "@collected_goal_5000":{"metric":"collected","target":5000,"reward":300,"description":"@career_pickups"},
 "@collected_goal_10000":{"metric":"collected","target":10000,"reward":400,"description":"@career_pickups"},
 "@collected_goal_20000":{"metric":"collected","target":20000,"reward":500,"description":"@career_pickups"},
 "@collected_goal_50000":{"metric":"collected","target":50000,"reward":600,"description":"@career_pickups"},
 "@best_coins_goal_350":{"metric":"best_coins","target":350,"reward":100,"description":"@ride_pickups"},
 "@best_coins_goal_750":{"metric":"best_coins","target":750,"reward":200,"description":"@ride_pickups"},
 "@best_coins_goal_1000":{"metric":"best_coins","target":1000,"reward":300,"description":"@ride_pickups"},
 "@best_coins_goal_1500":{"metric":"best_coins","target":1500,"reward":400,"description":"@ride_pickups"},
 "@best_coins_goal_2000":{"metric":"best_coins","target":2000,"reward":500,"description":"@ride_pickups"},
 "@best_coins_goal_2500":{"metric":"best_coins","target":2500,"reward":600,"description":"@ride_pickups"}
}

# Distances in metres, durations in real ride seconds.
const EVENT_START=500.
const EVENT_INTERVAL=750.
const EVENT_REST=12.
const EVENT_PICKUPS={22:"@danger_zone",23:"@gold_rush"}
const RIDE_EVENTS={
 "@gold_rush":{"seconds":15.,"extra_coins":[-6.5,-.5,2.5],"hazard":-1},
 "@danger_zone":{"seconds":15.,"extra_coins":[-6.5,2.5],"hazard":8}
}
