//+==================================================================+
//|  OPTIMUS OS v0.1 — Recursive Curve Organism            (XAUUSD) |
//|                                                                  |
//|  A ground-up rebuild of the FALCON reasoning core around ONE     |
//|  ontology, transplanting FALCON's proven detector organs         |
//|  (series kernel · physics · structure · FU · multi-TF scan)      |
//|  verbatim, and rebuilding everything that was orphaned or        |
//|  ontologically wrong.                                            |
//|                                                                  |
//|  THE FOUR LAWS (validated in FALCON A/B before this build):      |
//|   LAW 5  VERDICT      — a break is a hypothesis; only the retest |
//|                         renders the verdict. Rungs are           |
//|                         INTACT -> PENDING -> HELD, never boolean.|
//|   LAW 6  CONSERVATION — unswept pools are debts; every campaign's|
//|                         target is the nearest unpaid debt; the   |
//|                         turn is not READY until arrival-side     |
//|                         debt is paid.                            |
//|   LAW 7  LOCALITY     — energy cleaning is scoped, signed and    |
//|                         revocable: a per-curve ledger, charged   |
//|                         by displacement INTO the arena,          |
//|                         discharged by rotation/sweeps AT it.     |
//|   LAW 8  UNITY        — one curve tree. Every high, low, POI     |
//|                         campaign and 4th-shift child is the SAME |
//|                         OCurve object. No parallel ontologies.   |
//|                                                                  |
//|  THE FIVE ORGAN SYSTEMS (FALCON Organism Plan):                  |
//|   S1 PERCEPTION  — Pool Ledger v2 (typed, quantified, lifecycle) |
//|                    + POI Engine (snXper 4-criterion validation). |
//|                    Campaigns are only BORN at earned zones.      |
//|   S2 COMPREHENSION — the curve engine: frozen delivery inventory,|
//|                    verdict ladder, SOS announce/earn, energy     |
//|                    ledger, first-strike vs entry-cycle history,  |
//|                    FU-respect campaign merge (Principle 9),      |
//|                    recursion (the 4th shift is a child curve).   |
//|   S3 CIRCADIAN   — the Day Campaign: day type DEDUCED from which |
//|                    Sydney/Asia pool was raided (a Law-6 read),   |
//|                    NY-cross TLD/THD, close-window management.    |
//|                    The clock schedules attention; raids decide.  |
//|   S4 ACTION      — the entry is a curve: REFINED (child FU at    |
//|                    the C4 precision sub-zone, stop beyond the FU |
//|                    wick only) vs AGGRESSIVE (0.5x size). Targets |
//|                    resolve in Law-6 order.                       |
//|   S5 SELF        — reflex layer (hard guards, never reasoned     |
//|                    around) + causal audit: the full law-state    |
//|                    vector is journaled at every decision so the  |
//|                    review can discriminate execution failure     |
//|                    from methodology failure.                     |
//|                                                                  |
//|  SHADOW MODE (InpShadowMode=true, DEFAULT): computes and journals|
//|  every decision, places NO orders. Run beside FALCON in the      |
//|  tester and diff the decision streams before going live.        |
//|                                                                  |
//|  v0.1 approximations flagged for red pen:                        |
//|   [A1] C3 flip discipline uses nearest reacted pool above/below  |
//|        the POI within the delivery leg as the flip reference.    |
//|   [A2] Trendline pools reserved in the enum, not yet scanned.    |
//|   [A3] Correlation organ (DXY/EURUSD) stubbed for v0.2.          |
//|   [A4] Verdict epsilon is per-rung: legTfAtr[k] * InpVerdictEps. |
//+==================================================================+
#property copyright "OPTIMUS OS"
#property version   "1.00"

#include <Trade\Trade.mqh>
CTrade otrade;

//==================================================================
// 1. ENUMS & CONSTANTS
//==================================================================
#define DIR_LONG   1
#define DIR_SHORT -1
#define DIR_NONE   0

// ---- rung ladder (absolute TFs) ----
#define NRUNG 7
ENUM_TIMEFRAMES O_RUNG_TF[NRUNG] = {PERIOD_M1,PERIOD_M5,PERIOD_M15,PERIOD_M30,PERIOD_H1,PERIOD_H4,PERIOD_D1};
string          O_RUNG_NM[NRUNG] = {"M1","M5","M15","M30","H1","H4","D1"};

// ---- LAW 5 verdict states per rung ----
#define RG_NOLEG    0   // no delivery leg at this rung (skipped)
#define RG_INTACT   1   // leg exists, unbroken
#define RG_PENDING  2   // body-closed beyond; verdict not rendered
#define RG_HELD     3   // retested and held -> shift banked
// (a PENDING that recloses against the orient reverts to INTACT and
//  publishes rejection evidence to the mirrored curve)

// ---- curve status ----
#define CS_BUILDING 0
#define CS_SOSLOCK  1   // top leg PENDING/announced -> expansion locked
#define CS_READY    2   // at zone, ledger<=0, debt paid
#define CS_COMPLETE 3   // SOS earned + confirm + ready
#define CS_DORMANT  4   // alive, price away (ladder keeps running)
#define CS_DEAD     5

// ---- strike/entry-cycle read (F16: the distinction that liquidates) ----
#define SK_FIRST_STRIKE 0
#define SK_BUILDING     1
#define SK_ENTRY_CYCLE  2

// ---- pool types (Pool Ledger v2 — snXper taxonomy) ----
#define PL_SWING     0
#define PL_EQH       1
#define PL_EQL       2
#define PL_SYD_H     3
#define PL_SYD_L     4
#define PL_ASIA_H    5
#define PL_ASIA_L    6
#define PL_LDN_H     7
#define PL_LDN_L     8
#define PL_PDH       9
#define PL_PDL      10
#define PL_WEEK_H   11
#define PL_WEEK_L   12
#define PL_ROUND    13
#define PL_TREND    14   // [A2] reserved

// ---- day campaign (snXper daily cycle, gold clock) ----
#define DC_SYDNEY    0
#define DC_RAID      1
#define DC_ASIA_FORM 2
#define DC_ASIA_EXP  3
#define DC_FRANKFURT 4
#define DC_LONDON    5
#define DC_NYCROSS   6
#define DC_EXPANSION 7
#define DC_LATE      8
#define DC_CLOSE     9

#define DAY_UNKNOWN  0
#define DAY_BULL     1
#define DAY_BEAR    -1
#define DAY_ONESIDED 2

// ---- entry classes ----
#define EN_NONE       0
#define EN_REFINED    1
#define EN_AGGRESSIVE 2

// ---- capacities ----
#define MAX_POOLS  512
#define MAX_POI     16
#define MAX_CURVE   24
#define MAX_DEPTH    2

//==================================================================
// 2. INPUTS
//==================================================================
input group "=== Mode ==="
input bool   InpShadowMode      = true;    // SHADOW: journal decisions, place no orders
input ENUM_TIMEFRAMES InpOperatingTF = PERIOD_M5;
input int    InpSeriesBars      = 1200;

input group "=== Detectors (FALCON-proven values) ==="
input int    InpAtrLen          = 20;
input int    InpStructLen       = 5;      // pivot half-length (structure)
input int    InpEffLen          = 10;
input double InpEffThresh       = 0.45;
input double InpDispThresh      = 1.10;
input double InpChochBufATR     = 0.15;
input int    InpFuLookback      = 30;
input double InpFuWickFrac      = 0.55;

input group "=== LAW 5 — Verdict ==="
input double InpVerdictEps      = 0.35;   // [A4] retest tolerance, x rung-TF ATR
input int    InpPendingMaxBars  = 400;    // a PENDING older than this (op-TF bars) folds to INTACT

input group "=== LAW 6 — Pools / Debt ==="
input double InpPoolMergeATR    = 0.15;   // EQH/EQL cluster tolerance x ATR
input double InpPoolMinWeight   = 0.60;   // min cluster weight to be a target
input double InpRoundStep       = 10.0;   // XAUUSD round-number step
input int    InpPoolMaxAgeBars  = 5000;

input group "=== LAW 7 — Energy ==="
input double InpArenaATR        = 3.0;    // arena half-width around zone, x ATR
input double InpChargeScale     = 1.0;    // displacement->charge
input double InpDischargeRot    = 0.55;   // rotation bar discharge
input double InpDischargeSweep  = 2.20;   // pool sweep at zone discharge
input double InpManipBandScale  = 0.40;   // charge scale inside 61.8-70.5 band

input group "=== S1 — POI criteria ==="
input bool   InpPOIRequireAll   = true;   // enforce C1..C4 (snXper hard rule)
input double InpFib618          = 0.618;
input double InpFib705          = 0.705;
input double InpZonePadATR      = 0.50;

input group "=== S2 — Campaign ==="
input int    InpCurveMaxAge     = 3500;   // op-TF bars
input double InpInvalidateATR   = 1.5;    // decisive close beyond far side
input int    InpDwellBaseline   = 36;     // ~3h in M5 bars, scaled by compression

input group "=== S3 — Day Campaign ==="
input bool   InpUseDayContext   = true;
input bool   InpCounterNeedFull = true;   // counter-day needs SOS EARNED + confirm
input double InpCounterRiskMult = 0.5;    // snXper counter-trend sizing

input group "=== S4 — Execution ==="
input double InpRiskPct         = 1.0;
input double InpMinAbsRisk      = 5.0;    // $ floor (backtest geometry finding)
input double InpMaxTotalRiskPct = 3.0;
input int    InpMaxPositions    = 2;
input double InpStopBufATR      = 0.15;   // beyond FU wick
input double InpAggStopATR      = 1.25;   // aggressive stop beyond zone far side
input double InpTP1PartialPct   = 50.0;
input double InpHardTPUsd       = 40.0;   // close-window hard TP distance ($)

input group "=== S5 — Reflexes ==="
input double InpDailyLossPct    = 3.0;
input double InpWeeklyLossPct   = 5.0;
input int    InpRevengeMinutes  = 10;
input int    InpMaxStopsPerPOI  = 3;
input int    InpMagic           = 720001;

//==================================================================
// 3. SERIES KERNEL  (transplanted: FalconSeries.mqh)
//==================================================================
double   gClose[], gHigh[], gLow[], gOpen[];
datetime gTime[];
int      g_atrH=INVALID_HANDLE, g_atrFastH=INVALID_HANDLE, g_atrSlowH=INVALID_HANDLE;
datetime g_lastBarTime=0;
int      g_bar=0;                     // synthetic monotonic bar index

bool O_RefreshSeries()
{
   int need=MathMax(InpSeriesBars,500);
   ArraySetAsSeries(gClose,true); ArraySetAsSeries(gHigh,true);
   ArraySetAsSeries(gLow,true);   ArraySetAsSeries(gOpen,true);
   ArraySetAsSeries(gTime,true);
   if(CopyClose(_Symbol,InpOperatingTF,0,need,gClose)<=0) return(false);
   if(CopyHigh (_Symbol,InpOperatingTF,0,need,gHigh )<=0) return(false);
   if(CopyLow  (_Symbol,InpOperatingTF,0,need,gLow  )<=0) return(false);
   if(CopyOpen (_Symbol,InpOperatingTF,0,need,gOpen )<=0) return(false);
   if(CopyTime (_Symbol,InpOperatingTF,0,need,gTime )<=0) return(false);
   return(true);
}
int  O_Bars(){ return((int)ArraySize(gClose)); }
bool O_NewBar()
{
   if(gTime[0]!=g_lastBarTime){ g_lastBarTime=gTime[0]; g_bar++; return(true); }
   return(false);
}
double O_ATR(const int shift,const int variant=0)
{
   int h=INVALID_HANDLE;
   if(variant==0){ if(g_atrH==INVALID_HANDLE)     g_atrH    =iATR(_Symbol,InpOperatingTF,InpAtrLen); h=g_atrH; }
   else if(variant==1){ if(g_atrFastH==INVALID_HANDLE) g_atrFastH=iATR(_Symbol,InpOperatingTF,15); h=g_atrFastH; }
   else { if(g_atrSlowH==INVALID_HANDLE) g_atrSlowH=iATR(_Symbol,InpOperatingTF,30); h=g_atrSlowH; }
   if(h==INVALID_HANDLE) return(0);
   double b[]; ArraySetAsSeries(b,true);
   if(CopyBuffer(h,0,shift,1,b)<1) return(0);
   return(b[0]);
}
bool O_IsPivotHigh(const int c,const int len)
{
   int n=O_Bars(); if(c<=0||c>=n) return(false);
   double h=gHigh[c];
   for(int k=1;k<=len;k++){ if(c+k>=n||c-k<0) return(false);
      if(h<=gHigh[c+k]||h<=gHigh[c-k]) return(false); }
   return(true);
}
bool O_IsPivotLow(const int c,const int len)
{
   int n=O_Bars(); if(c<=0||c>=n) return(false);
   double l=gLow[c];
   for(int k=1;k<=len;k++){ if(c+k>=n||c-k<0) return(false);
      if(l>=gLow[c+k]||l>=gLow[c-k]) return(false); }
   return(true);
}
double O_EMA(const double prev,const double v,const int p){ return(prev+(2.0/(p+1.0))*(v-prev)); }
double O_Clamp(const double v,const double lo,const double hi){ return(v<lo?lo:v>hi?hi:v); }
double O_Highest(const int from,const int len)
{ double m=-DBL_MAX; int n=O_Bars(); for(int i=from;i<from+len&&i<n;i++) if(gHigh[i]>m)m=gHigh[i]; return(m==-DBL_MAX?0:m); }
double O_Lowest(const int from,const int len)
{ double m=DBL_MAX;  int n=O_Bars(); for(int i=from;i<from+len&&i<n;i++) if(gLow[i]<m)m=gLow[i];  return(m==DBL_MAX?0:m); }

//==================================================================
// 4. PHYSICS  (transplanted: ME_UpdatePhysics, fields Optimus uses)
//==================================================================
struct OPhysics
{
   double atr, atrFast, atrSlow;
   double velocity, acceleration;
   double efficiency, displacement;
   double energy, compression;
   bool   bullImpulse, bearImpulse;
};
OPhysics g_phys;
double px_vel=0, px_velPrev=0, px_acc=0, px_accPrev=0; bool px_init=false;

void O_Physics()
{
   OPhysics p; ZeroMemory(p);
   double atr=O_ATR(1,0);
   p.atr=atr; p.atrFast=O_ATR(1,1); p.atrSlow=O_ATR(1,2);
   double d=gClose[1]-gClose[2];
   if(!px_init){ px_vel=d; px_velPrev=d; px_acc=0; px_accPrev=0; px_init=true; }
   else{ px_velPrev=px_vel; px_vel=O_EMA(px_vel,d,3); px_accPrev=px_acc; px_acc=px_vel-px_velPrev; }
   p.velocity=px_vel; p.acceleration=px_acc;

   int eff=InpEffLen;
   double mv=MathAbs(gClose[1]-gClose[1+eff]);
   double ps=0; for(int i=1;i<=eff;i++) ps+=MathAbs(gClose[i]-gClose[i+1]);
   p.efficiency  =(ps>0? mv/ps : 0);
   p.displacement=(gHigh[1]-gLow[1])/MathMax(atr,1e-10);

   bool og=(gClose[1]>gOpen[1]), ol=(gClose[1]<gOpen[1]);
   p.bullImpulse=(p.efficiency>InpEffThresh && px_vel>px_velPrev && px_acc>0 && og && p.displacement>InpDispThresh);
   p.bearImpulse=(p.efficiency>InpEffThresh && px_vel<px_velPrev && px_acc<0 && ol && p.displacement>InpDispThresh);

   double expScore=O_Clamp((p.efficiency>InpEffThresh? p.efficiency*60.0 : p.efficiency*30.0)
                 +(p.displacement>InpDispThresh? (p.displacement/MathMax(InpDispThresh,1e-10)-1.0)*20.0:0.0),0,100);
   p.energy     =O_Clamp(expScore*0.5+((p.bullImpulse||p.bearImpulse)?30.0:0.0)+p.efficiency*20.0,0,100);
   p.compression=O_Clamp((1.0-MathMin(p.displacement/MathMax(InpDispThresh,1e-10),1.0))*60.0
                 +(1.0-MathMin(p.efficiency/MathMax(InpEffThresh,1e-10),1.0))*40.0,0,100);
   g_phys=p;
}

//==================================================================
// 5. STRUCTURE  (transplanted: ME_UpdateStructure)
//==================================================================
struct OStructure
{
   double swingHigh, swingLow, prevSwingHigh, prevSwingLow;
   bool   hh,hl,lh,ll;
   int    bos, choch, trend;
   int    lastPivotDir;        // +1 pivot-high confirmed this bar, -1 pivot-low, 0 none
   double lastPivotPrice;
   int    lastPivotBar;        // op-TF series index of the pivot (center)
};
OStructure g_struct;
double st_curSH=0, st_curSL=0, st_prSH=0, st_prSL=0;

void O_Structure()
{
   OStructure s=g_struct;
   s.lastPivotDir=0; s.lastPivotPrice=0; s.lastPivotBar=0;
   double atr=g_phys.atr;
   int pv=InpStructLen, center=pv+1;

   if(O_IsPivotHigh(center,pv))
   { st_prSH=(st_curSH==0? gHigh[center] : st_curSH); st_curSH=gHigh[center];
     s.lastPivotDir=1;  s.lastPivotPrice=gHigh[center]; s.lastPivotBar=center; }
   else if(O_IsPivotLow(center,pv))
   { st_prSL=(st_curSL==0? gLow[center] : st_curSL);  st_curSL=gLow[center];
     s.lastPivotDir=-1; s.lastPivotPrice=gLow[center]; s.lastPivotBar=center; }

   double c1=gClose[1];
   bool bullBOS=(st_prSH!=0 && c1>st_prSH);
   bool bearBOS=(st_prSL!=0 && c1<st_prSL);
   bool bullCH =(st_prSH!=0 && c1>st_prSH+atr*InpChochBufATR);
   bool bearCH =(st_prSL!=0 && c1<st_prSL-atr*InpChochBufATR);

   s.swingHigh=st_curSH; s.swingLow=st_curSL;
   s.prevSwingHigh=st_prSH; s.prevSwingLow=st_prSL;
   s.hh=(st_curSH!=0&&st_prSH!=0&&st_curSH>st_prSH);
   s.lh=(st_curSH!=0&&st_prSH!=0&&st_curSH<st_prSH);
   s.hl=(st_curSL!=0&&st_prSL!=0&&st_curSL>st_prSL);
   s.ll=(st_curSL!=0&&st_prSL!=0&&st_curSL<st_prSL);
   s.bos  =bullBOS? DIR_LONG : bearBOS? DIR_SHORT : DIR_NONE;
   s.choch=bullCH ? DIR_LONG : bearCH ? DIR_SHORT : DIR_NONE;
   if(s.hh&&s.hl) s.trend=DIR_LONG; else if(s.lh&&s.ll) s.trend=DIR_SHORT;
   else if(bullBOS) s.trend=DIR_LONG; else if(bearBOS) s.trend=DIR_SHORT;
   g_struct=s;
}

//==================================================================
// 6. FU ENGINE  (transplanted: ME_UpdateFU — the rejection/flip candle)
//==================================================================
struct OFU
{
   bool   active; int dir; int bornBar;
   double tip, zoneTop, zoneBot;
   double strength;
};
OFU g_fu;

void O_FU()
{
   OFU fu=g_fu;
   double atr=g_phys.atr;
   int lb=InpFuLookback;
   double rng=MathMax(gHigh[1]-gLow[1],1e-10);
   double pHi=O_Highest(2,lb), pLo=O_Lowest(2,lb);
   double uw=(gHigh[1]-MathMax(gOpen[1],gClose[1]))/rng;
   double lw=(MathMin(gOpen[1],gClose[1])-gLow[1])/rng;
   bool localTop=gHigh[1]>=O_Highest(1,lb);
   bool localBot=gLow[1] <=O_Lowest(1,lb);
   bool bear=uw>=InpFuWickFrac && ((pHi!=0&&gHigh[1]>=pHi&&gClose[1]<pHi)||(localTop&&gClose[1]<gOpen[1]));
   bool bull=lw>=InpFuWickFrac && ((pLo!=0&&gLow[1] <=pLo&&gClose[1]>pLo)||(localBot&&gClose[1]>gOpen[1]));
   if(bear)
   { fu.dir=DIR_SHORT; fu.tip=gHigh[1]; double bH=MathMax(gOpen[1],gClose[1]);
     fu.zoneTop=fu.tip; fu.zoneBot=bH; fu.active=true; fu.bornBar=g_bar; }
   else if(bull)
   { fu.dir=DIR_LONG; fu.tip=gLow[1]; double bL=MathMin(gOpen[1],gClose[1]);
     fu.zoneTop=bL; fu.zoneBot=fu.tip; fu.active=true; fu.bornBar=g_bar; }
   double wk=(fu.active? (fu.dir==DIR_SHORT? (fu.tip-MathMax(gOpen[1],gClose[1])) :
                          (MathMin(gOpen[1],gClose[1])-fu.tip))/MathMax(atr,1e-10) : 0);
   fu.strength=O_Clamp(wk*40.0,0,100);
   g_fu=fu;
}

//==================================================================
// 7. MULTI-TF INVENTORY SCAN (transplanted: ME_TFZones essentials)
//    Per rung: current swing pair + that TF's own ATR. This is the
//    raw material LAW-1 inventory freezes from, delivery-scoped at
//    freeze time (see O_FreezeInventory).
//==================================================================
struct OTFRung
{
   bool   valid;
   double atr;
   double swingHi, swingLo;
   int    swingHiBarTime, swingLoBarTime;  // server time (sec) of the swing bars
};
OTFRung g_rung[NRUNG];

void O_ScanRung(const int idx)
{
   ENUM_TIMEFRAMES tf=O_RUNG_TF[idx];
   int pv=InpStructLen;
   int need=pv*2+InpAtrLen+30;
   double h[],l[]; datetime t[];
   ArraySetAsSeries(h,true); ArraySetAsSeries(l,true); ArraySetAsSeries(t,true);
   if(CopyHigh(_Symbol,tf,0,need,h)<need){ g_rung[idx].valid=false; return; }
   if(CopyLow (_Symbol,tf,0,need,l)<need){ g_rung[idx].valid=false; return; }
   if(CopyTime(_Symbol,tf,0,need,t)<need){ g_rung[idx].valid=false; return; }

   double atr=0; for(int i=1;i<=InpAtrLen;i++) atr+=(h[i]-l[i]); atr/=MathMax(InpAtrLen,1);
   g_rung[idx].atr=MathMax(atr,1e-9);

   int center=pv+1; bool isH=true,isL=true;
   for(int k=1;k<=pv;k++)
   { if(h[center]<=h[center+k]||h[center]<=h[center-k]) isH=false;
     if(l[center]>=l[center+k]||l[center]>=l[center-k]) isL=false; }
   if(isH){ g_rung[idx].swingHi=h[center]; g_rung[idx].swingHiBarTime=(int)t[center]; }
   if(isL){ g_rung[idx].swingLo=l[center]; g_rung[idx].swingLoBarTime=(int)t[center]; }
   g_rung[idx].valid=true;
}
void O_ScanAllRungs(){ for(int i=0;i<NRUNG;i++) O_ScanRung(i); }

//==================================================================
// 8. SYSTEM 1a — POOL LEDGER v2 (LAW 6: the debt book)
//    Typed, quantified, lifecycle-tracked resting-order geography.
//==================================================================
struct OPool
{
   bool   active;
   double price;
   int    type;        // PL_*
   int    side;        // +1 = pool ABOVE origin (stops above highs), -1 below
   double weight;      // quantification (reaction range / clustering)
   int    bornBar;
   bool   grabbed;
   int    raidBar;
   bool   reacted;     // price reacted off it post-grab (flip evidence, [A1])
};
OPool g_pool[MAX_POOLS];
int   g_poolCount=0;

int O_PoolAlloc()
{
   for(int i=0;i<MAX_POOLS;i++) if(!g_pool[i].active) return(i);
   // evict oldest grabbed
   int worst=-1,age=-1;
   for(int i=0;i<MAX_POOLS;i++)
   { int a=g_bar-g_pool[i].bornBar;
     if(g_pool[i].grabbed && a>age){ age=a; worst=i; } }
   if(worst<0){ worst=0; }
   return(worst);
}

// push (with EQH/EQL clustering: merge into an unswept same-side pool
// within tolerance -> the cluster IS the equal-highs/lows object)
void O_PoolPush(const double price,const int type,const int side,const double weight)
{
   double tol=g_phys.atr*InpPoolMergeATR;
   for(int i=0;i<MAX_POOLS;i++)
   {
      if(!g_pool[i].active||g_pool[i].grabbed) continue;
      if(g_pool[i].side!=side) continue;
      if(MathAbs(g_pool[i].price-price)<=tol)
      {
         g_pool[i].price=(g_pool[i].price*g_pool[i].weight+price*weight)/(g_pool[i].weight+weight);
         g_pool[i].weight+=weight;
         if(g_pool[i].type==PL_SWING) g_pool[i].type=(side>0? PL_EQH:PL_EQL);
         return;
      }
   }
   int k=O_PoolAlloc();
   g_pool[k].active=true; g_pool[k].price=price; g_pool[k].type=type; g_pool[k].side=side;
   g_pool[k].weight=weight; g_pool[k].bornBar=g_bar; g_pool[k].grabbed=false;
   g_pool[k].raidBar=0; g_pool[k].reacted=false;
   if(k>=g_poolCount) g_poolCount=k+1;
}

// upsert a named session/day pool (single instance per type)
void O_PoolUpsert(const double price,const int type,const int side,const double weight)
{
   if(price<=0) return;
   for(int i=0;i<MAX_POOLS;i++)
      if(g_pool[i].active && g_pool[i].type==type && !g_pool[i].grabbed)
      { g_pool[i].price=price; g_pool[i].weight=weight; return; }
   int k=O_PoolAlloc();
   g_pool[k].active=true; g_pool[k].price=price; g_pool[k].type=type; g_pool[k].side=side;
   g_pool[k].weight=weight; g_pool[k].bornBar=g_bar; g_pool[k].grabbed=false;
   g_pool[k].raidBar=0; g_pool[k].reacted=false;
   if(k>=g_poolCount) g_poolCount=k+1;
}

int  g_lastSweepBar=-1;           // any pool grabbed this bar (Law-7 discharge hook)
int  g_lastSweepSide=0;

void O_PoolLifecycle()
{
   double hi=gHigh[1], lo=gLow[1], c1=gClose[1];
   for(int i=0;i<MAX_POOLS;i++)
   {
      if(!g_pool[i].active) continue;
      if(g_bar-g_pool[i].bornBar>InpPoolMaxAgeBars && g_pool[i].grabbed)
      { g_pool[i].active=false; continue; }
      if(!g_pool[i].grabbed)
      {
         bool taken=(g_pool[i].side>0? hi>g_pool[i].price : lo<g_pool[i].price);
         if(taken)
         { g_pool[i].grabbed=true; g_pool[i].raidBar=g_bar;
           g_lastSweepBar=g_bar; g_lastSweepSide=g_pool[i].side;
           // sweep-and-reject read (close back inside) = reaction evidence
           bool rej=(g_pool[i].side>0? c1<g_pool[i].price : c1>g_pool[i].price);
           if(rej) g_pool[i].reacted=true; }
      }
   }
}

// feed the ledger from structure pivots (SWING pools) + rounds
void O_PoolFeed()
{
   if(g_struct.lastPivotDir==1)
      O_PoolPush(g_struct.lastPivotPrice,PL_SWING,+1,
                 MathMax((gHigh[g_struct.lastPivotBar]-gLow[g_struct.lastPivotBar])/MathMax(g_phys.atr,1e-10),0.1));
   if(g_struct.lastPivotDir==-1)
      O_PoolPush(g_struct.lastPivotPrice,PL_SWING,-1,
                 MathMax((gHigh[g_struct.lastPivotBar]-gLow[g_struct.lastPivotBar])/MathMax(g_phys.atr,1e-10),0.1));

   // round numbers bracketing price (weight: 00s heavier than 10s)
   double c=gClose[1];
   double rUp=MathCeil(c/InpRoundStep)*InpRoundStep;
   double rDn=MathFloor(c/InpRoundStep)*InpRoundStep;
   double wU=(MathAbs(MathMod(rUp,100.0))<1e-6? 0.9:0.35);
   double wD=(MathAbs(MathMod(rDn,100.0))<1e-6? 0.9:0.35);
   O_PoolUpsertRound(rUp,+1,wU);
   O_PoolUpsertRound(rDn,-1,wD);

   // PDH/PDL + weekly
   double pdh=iHigh(_Symbol,PERIOD_D1,1), pdl=iLow(_Symbol,PERIOD_D1,1);
   double wkh=iHigh(_Symbol,PERIOD_W1,1), wkl=iLow(_Symbol,PERIOD_W1,1);
   O_PoolUpsert(pdh,PL_PDH,+1,1.6);  O_PoolUpsert(pdl,PL_PDL,-1,1.6);
   O_PoolUpsert(wkh,PL_WEEK_H,+1,2.2); O_PoolUpsert(wkl,PL_WEEK_L,-1,2.2);
}
void O_PoolUpsertRound(const double price,const int side,const double w)
{
   for(int i=0;i<MAX_POOLS;i++)
      if(g_pool[i].active && g_pool[i].type==PL_ROUND && !g_pool[i].grabbed
         && MathAbs(g_pool[i].price-price)<1e-6) return;
   O_PoolUpsert(price,PL_ROUND,side,w);
}

// ---- LAW 6 queries ----
// nearest unswept pool cluster beyond `from` in `dir`, min weight
int O_NearestDebt(const double from,const int dir,const double minW)
{
   int best=-1; double bd=DBL_MAX;
   for(int i=0;i<MAX_POOLS;i++)
   {
      if(!g_pool[i].active||g_pool[i].grabbed) continue;
      if(g_pool[i].weight<minW) continue;
      bool beyond=(dir==DIR_LONG? g_pool[i].price>from : g_pool[i].price<from);
      if(!beyond) continue;
      double d=MathAbs(g_pool[i].price-from);
      if(d<bd){ bd=d; best=i; }
   }
   return(best);
}
// count of unpaid arrival-side debts inside the arena on the far side of a zone
int O_ArrivalDebt(const double zoneNear,const double zoneFar,const int orient,const double arena)
{
   int n=0;
   for(int i=0;i<MAX_POOLS;i++)
   {
      if(!g_pool[i].active||g_pool[i].grabbed) continue;
      if(g_pool[i].weight<InpPoolMinWeight*0.5) continue;
      if(orient==DIR_LONG)   // demand: debts BELOW the zone
      { if(g_pool[i].price<zoneNear && g_pool[i].price>zoneFar-arena) n++; }
      else                   // supply: debts ABOVE
      { if(g_pool[i].price>zoneNear && g_pool[i].price<zoneFar+arena) n++; }
   }
   return(n);
}

//==================================================================
// 9. SYSTEM 3 — THE DAY CAMPAIGN (circadian organ)
//    The clock schedules attention; RAIDS decide. Day type is a
//    LAW-6 deduction: which side's stops were spent.
//==================================================================
struct ODay
{
   int    cycle;                 // DC_*
   int    dayType;               // DAY_*
   double sydHi, sydLo, asiaHi, asiaLo, ldnHi, ldnLo;
   double tHigh, tLow;
   bool   tldPrinted, thdPrinted;
   bool   closeWindow;
   int    dayStartBar;
};
ODay g_day;
int  gd_lastDayOfYear=-1;

int O_GmtHour(){ MqlDateTime dt; TimeToStruct(TimeGMT(),dt); return(dt.hour); }

void O_DayReset()
{
   g_day.dayType=DAY_UNKNOWN;
   g_day.sydHi=0; g_day.sydLo=0; g_day.asiaHi=0; g_day.asiaLo=0;
   g_day.ldnHi=0; g_day.ldnLo=0; g_day.tHigh=0; g_day.tLow=0;
   g_day.tldPrinted=false; g_day.thdPrinted=false;
   g_day.dayStartBar=g_bar;
}

void O_DayEngine()
{
   int hh=O_GmtHour();
   MqlDateTime dt; TimeToStruct(TimeGMT(),dt);
   if(dt.day_of_year!=gd_lastDayOfYear && hh>=23)
   { gd_lastDayOfYear=dt.day_of_year; O_DayReset(); }

   int cyc = (hh==23)? DC_SYDNEY : (hh==0)? DC_RAID :
             (hh>=1&&hh<3)? DC_ASIA_FORM : (hh>=3&&hh<5)? DC_ASIA_EXP :
             (hh>=5&&hh<7)? DC_FRANKFURT : (hh>=7&&hh<12)? DC_LONDON :
             (hh>=12&&hh<13)? DC_NYCROSS : (hh>=13&&hh<17)? DC_EXPANSION :
             (hh>=17&&hh<21)? DC_LATE : DC_CLOSE;
   g_day.cycle=cyc;
   g_day.closeWindow=(cyc==DC_CLOSE || cyc==DC_SYDNEY);

   double hi=gHigh[1], lo=gLow[1];

   if(cyc==DC_SYDNEY)
   { if(hi>g_day.sydHi||g_day.sydHi==0) g_day.sydHi=hi;
     if(lo<g_day.sydLo||g_day.sydLo==0) g_day.sydLo=lo;
     O_PoolUpsert(g_day.sydHi,PL_SYD_H,+1,1.2); O_PoolUpsert(g_day.sydLo,PL_SYD_L,-1,1.2); }

   if(cyc==DC_RAID && g_day.dayType==DAY_UNKNOWN)
   {
      bool lowRaided =(g_day.sydLo>0 && lo<g_day.sydLo);
      bool highRaided=(g_day.sydHi>0 && hi>g_day.sydHi);
      if(lowRaided && !highRaided)  g_day.dayType=DAY_BULL;
      if(highRaided && !lowRaided)  g_day.dayType=DAY_BEAR;
      if(lowRaided && highRaided)   g_day.dayType=DAY_ONESIDED;
   }
   if(cyc>=DC_ASIA_FORM && g_day.dayType==DAY_UNKNOWN && cyc>=DC_LONDON)
      g_day.dayType=DAY_ONESIDED;    // never resolved -> one-sided model

   if(cyc==DC_ASIA_FORM||cyc==DC_ASIA_EXP)
   { if(hi>g_day.asiaHi||g_day.asiaHi==0) g_day.asiaHi=hi;
     if(lo<g_day.asiaLo||g_day.asiaLo==0) g_day.asiaLo=lo;
     O_PoolUpsert(g_day.asiaHi,PL_ASIA_H,+1,1.4); O_PoolUpsert(g_day.asiaLo,PL_ASIA_L,-1,1.4);
     if(O_GmtHour()==3){ g_day.tHigh=MathMax(g_day.tHigh,hi); g_day.tLow=(g_day.tLow==0? lo:MathMin(g_day.tLow,lo)); } }

   if(cyc==DC_LONDON)
   { if(hi>g_day.ldnHi||g_day.ldnHi==0) g_day.ldnHi=hi;
     if(lo<g_day.ldnLo||g_day.ldnLo==0) g_day.ldnLo=lo;
     O_PoolUpsert(g_day.ldnHi,PL_LDN_H,+1,1.3); O_PoolUpsert(g_day.ldnLo,PL_LDN_L,-1,1.3); }

   if(cyc==DC_NYCROSS)
   {
      if(g_day.dayType==DAY_BULL && g_day.ldnLo>0 && lo<g_day.ldnLo) g_day.tldPrinted=true;
      if(g_day.dayType==DAY_BEAR && g_day.ldnHi>0 && hi>g_day.ldnHi) g_day.thdPrinted=true;
   }
}

// day-context permission for a proposed direction (asymmetric evidence)
bool O_DayPermits(const int dir,const bool sosEarned,const bool confirmDone)
{
   if(!InpUseDayContext) return(true);
   if(g_day.dayType==DAY_UNKNOWN||g_day.dayType==DAY_ONESIDED) return(true);
   int dayDir=(g_day.dayType==DAY_BULL? DIR_LONG:DIR_SHORT);
   if(dir==dayDir) return(true);
   // counter-day: raise the evidence bar (never a blind block — fluid regime)
   if(InpCounterNeedFull) return(sosEarned && confirmDone);
   return(true);
}

//==================================================================
// 10. SYSTEM 1b — POI ENGINE (snXper 4-criterion validation)
//     Zones must EARN the right to be reasoned about. Campaigns are
//     only born at valid POIs.
//==================================================================
struct OPOI
{
   bool   active, valid;
   int    dir;                 // DIR_LONG = demand POI, DIR_SHORT = supply
   double top, bot, precision; // C4 sub-zone level
   bool   c1_causal, c2_freeFed, c3_belowFlip, c4_precision;
   bool   inducement;          // reaction sits in the 61.8-70.5 band of the delivery leg
   double delivOrigin;         // delivery-leg origin (for the fib band + energy scaling)
   int    bornBar;
   int    stopsHere;           // reflex: 3 stops at same POI -> frozen
   bool   frozen;
};
OPOI g_poi[MAX_POI];

int O_POIFind(const int dir,const double mid,const double tol)
{
   for(int i=0;i<MAX_POI;i++)
      if(g_poi[i].active && g_poi[i].dir==dir
         && MathAbs((g_poi[i].top+g_poi[i].bot)*0.5-mid)<=tol) return(i);
   return(-1);
}
int O_POIAlloc()
{
   for(int i=0;i<MAX_POI;i++) if(!g_poi[i].active) return(i);
   int worst=0,age=-1;
   for(int i=0;i<MAX_POI;i++){ int a=g_bar-g_poi[i].bornBar; if(a>age){age=a;worst=i;} }
   return(worst);
}

// C2: (a) zone body FREE of unswept pools inside it, (b) FED — >=1 unswept
// pool between price and the zone (the fuel that magnetises price there)
void O_POI_C2(OPOI &p)
{
   double lo=MathMin(p.top,p.bot), hi=MathMax(p.top,p.bot);
   bool freeOf=true, fed=false;
   double c=gClose[1];
   for(int i=0;i<MAX_POOLS;i++)
   {
      if(!g_pool[i].active||g_pool[i].grabbed) continue;
      if(g_pool[i].price>lo && g_pool[i].price<hi && g_pool[i].weight>=InpPoolMinWeight)
         freeOf=false;
      if(p.dir==DIR_LONG  && g_pool[i].price<c && g_pool[i].price>hi) fed=true;
      if(p.dir==DIR_SHORT && g_pool[i].price>c && g_pool[i].price<lo) fed=true;
   }
   p.c2_freeFed=(freeOf&&fed);
}

// C3 [A1]: below the flip — the nearest REACTED (grabbed+rejected) pool
// between price and the POI acts as the visible flip reference; a demand
// POI at/above it is an inducement structure. Plus the fib interference
// band classification of the delivery leg (61.8-70.5).
void O_POI_C3(OPOI &p)
{
   double mid=(p.top+p.bot)*0.5, c=gClose[1];
   double flipRef=0;
   for(int i=0;i<MAX_POOLS;i++)
   {
      if(!g_pool[i].active||!g_pool[i].reacted) continue;
      if(p.dir==DIR_LONG && g_pool[i].price<c && g_pool[i].price>mid)
         if(flipRef==0||g_pool[i].price<flipRef) flipRef=g_pool[i].price;   // lowest flip
      if(p.dir==DIR_SHORT && g_pool[i].price>c && g_pool[i].price<mid)
         if(flipRef==0||g_pool[i].price>flipRef) flipRef=g_pool[i].price;
   }
   p.c3_belowFlip=(flipRef==0)? true :
      (p.dir==DIR_LONG? p.top<flipRef : p.bot>flipRef);

   // fib interference band of the delivery leg
   p.inducement=false;
   if(p.delivOrigin>0)
   {
      double a=p.delivOrigin, b=mid;
      double f618=a+(b-a)*InpFib618, f705=a+(b-a)*InpFib705;
      double bandLo=MathMin(f618,f705), bandHi=MathMax(f618,f705);
      if(mid>=bandLo && mid<=bandHi) p.inducement=true;
   }
   if(p.inducement) p.c3_belowFlip=false;   // an inducement zone is never terminal
}

// C4: precision sub-zone = the deepest pool INSIDE the zone ("last
// liquidity left"), else 25% depth from the far side
void O_POI_C4(OPOI &p)
{
   double lo=MathMin(p.top,p.bot), hi=MathMax(p.top,p.bot);
   double best=0;
   for(int i=0;i<MAX_POOLS;i++)
   {
      if(!g_pool[i].active) continue;
      if(g_pool[i].price<=lo||g_pool[i].price>=hi) continue;
      if(p.dir==DIR_LONG){ if(best==0||g_pool[i].price<best) best=g_pool[i].price; }
      else               { if(best==0||g_pool[i].price>best) best=g_pool[i].price; }
   }
   if(best==0) best=(p.dir==DIR_LONG? lo+(hi-lo)*0.25 : hi-(hi-lo)*0.25);
   p.precision=best;
   p.c4_precision=true;
}

// candidate zones from the rung scan: an OB-like opposing band around the
// owner-rung swing that preceded the most recent BOS (C1 causal read).
void O_POIEngine()
{
   double atr=g_phys.atr, c=gClose[1];
   double pad=atr*InpZonePadATR;

   // DEMAND candidate: last confirmed swing-low structure below price whose
   // break of st_prSH (bull BOS) it delivered -> causal zone (C1 approx:
   // the swing-low pivot preceding the current bull structure)
   if(g_struct.prevSwingLow>0 && g_struct.trend==DIR_LONG && g_struct.prevSwingLow<c)
   {
      double mid=g_struct.prevSwingLow;
      if(O_POIFind(DIR_LONG,mid,atr*2.0)<0)
      {
         int k=O_POIAlloc();
         g_poi[k].active=true; g_poi[k].dir=DIR_LONG;
         g_poi[k].top=mid+pad; g_poi[k].bot=mid-pad;
         g_poi[k].delivOrigin=g_struct.swingHigh;
         g_poi[k].c1_causal=true;
         g_poi[k].bornBar=g_bar; g_poi[k].stopsHere=0; g_poi[k].frozen=false;
      }
   }
   // SUPPLY candidate mirrored
   if(g_struct.prevSwingHigh>0 && g_struct.trend==DIR_SHORT && g_struct.prevSwingHigh>c)
   {
      double mid=g_struct.prevSwingHigh;
      if(O_POIFind(DIR_SHORT,mid,atr*2.0)<0)
      {
         int k=O_POIAlloc();
         g_poi[k].active=true; g_poi[k].dir=DIR_SHORT;
         g_poi[k].top=mid+pad; g_poi[k].bot=mid-pad;
         g_poi[k].delivOrigin=g_struct.swingLow;
         g_poi[k].c1_causal=true;
         g_poi[k].bornBar=g_bar; g_poi[k].stopsHere=0; g_poi[k].frozen=false;
      }
   }

   // (re)validate every live POI each bar — criteria are present-tense facts
   for(int i=0;i<MAX_POI;i++)
   {
      if(!g_poi[i].active) continue;
      // blown-through impulsively -> dead
      bool blown=(g_poi[i].dir==DIR_LONG?  gClose[1]<g_poi[i].bot-atr*InpInvalidateATR
                                         : gClose[1]>g_poi[i].top+atr*InpInvalidateATR);
      if(blown||g_bar-g_poi[i].bornBar>InpCurveMaxAge){ g_poi[i].active=false; continue; }
      O_POI_C2(g_poi[i]);
      O_POI_C3(g_poi[i]);
      O_POI_C4(g_poi[i]);
      g_poi[i].valid = InpPOIRequireAll
         ? (g_poi[i].c1_causal&&g_poi[i].c2_freeFed&&g_poi[i].c3_belowFlip&&g_poi[i].c4_precision&&!g_poi[i].frozen)
         : (g_poi[i].c1_causal&&!g_poi[i].frozen);
   }
}

//==================================================================
// 11. SYSTEM 2 — THE CURVE ENGINE (Laws 5/6/7/8 — the one ontology)
//==================================================================
struct OCurve
{
   bool   active;
   int    id, parentId, childId, depth;
   int    orient;                       // DIR_LONG turns up / DIR_SHORT down
   int    poiIdx;                       // owning POI (-1 for child micro-curves)
   double zoneTop, zoneBot, anchor;
   int    bornBar, ageBars;

   // LAW 5 / INV1-2-3 — frozen delivery inventory + verdict ladder
   int    rungState[NRUNG];             // RG_*
   double legLevel[NRUNG];
   double legTfAtr[NRUNG];              // per-rung TF ATR frozen at spawn ([A4] eps base)
   int    pendingBar[NRUNG];
   int    topLegRung, legCount;
   int    shiftCount, expectedShifts;
   bool   establishBanked;              // in-zone CHoCH in orient dir, latched ONCE
   bool   sosAnnounced, sosEarned;      // top leg PENDING vs HELD
   bool   confirmDone;                  // child complete OR FU-respect merge credit

   // LAW 7 — energy ledger (signed, revocable, LOCAL)
   double energyLedger;
   bool   turnReady;
   int    arrivalDebt;                  // LAW 6 unpaid debts on arrival side

   // LAW 6 — target
   double campTarget; int targetPool;

   // F16 history — first strike vs entry cycle
   int    strikeCount, recursionsSinceStrike, dwellBars, firstContactBar;
   int    strikeState;                  // SK_*
   bool   awayFromArena;                // price currently outside the arena
   bool   excursedSinceSOS;             // left the arena after SOS (charts 3-5:
                                        // the refuel child is only born on the
                                        // RETURN after a true excursion)
   double excurExtreme;                 // running extreme of the SOS excursion
   double excurBreakWick;               // SOS bar's mitigation wick (ontology:
                                        // pullbacks mitigate the breakout WICK)
   int    mirrorId;                     // opposing campaign spawned at the
                                        // excursion extreme (the high is a curve)
   bool   isMirror;                     // this curve IS such a mirror campaign
   // v0.2 build-leg candidate return zones — frozen at first excursion,
   // shallow->deep: [mitigation wick, unfinished build-leg swings..., POI precision].
   // Cleaning (LAW 7) arbitrates WHICH candidate is the real refuel by watching.
   double cand[5]; int candN; int candHit;

   int    status;
};
OCurve g_cv[MAX_CURVE];
int    g_cvSeq=0;

int O_CvById(const int id){ if(id<=0) return(-1);
   for(int i=0;i<MAX_CURVE;i++) if(g_cv[i].active&&g_cv[i].id==id) return(i); return(-1); }
int O_CvAlloc()
{
   for(int i=0;i<MAX_CURVE;i++) if(!g_cv[i].active) return(i);
   int worst=0,sc=-1;
   for(int i=0;i<MAX_CURVE;i++)
   { int s=(g_cv[i].status==CS_DEAD?100:g_cv[i].status==CS_COMPLETE?80:
            g_cv[i].status==CS_DORMANT?40:0)+g_cv[i].ageBars/50;
     if(s>sc){sc=s;worst=i;} }
   return(worst);
}
bool O_Beyond(const double px,const double lvl,const int d)
{ return(d==DIR_LONG? px>lvl : px<lvl); }
bool O_AtZone(const OCurve &c,const double px,const double atr)
{ double lo=MathMin(c.zoneBot,c.zoneTop)-atr*0.5, hi=MathMax(c.zoneBot,c.zoneTop)+atr*0.5;
  return(px>=lo&&px<=hi); }
bool O_InArena(const OCurve &c,const double px,const double atr)
{ double lo=MathMin(c.zoneBot,c.zoneTop)-atr*InpArenaATR, hi=MathMax(c.zoneBot,c.zoneTop)+atr*InpArenaATR;
  return(px>=lo&&px<=hi); }

//------------------------------------------------------------------
// INV1 — freeze the delivery-leg inventory, DELIVERY-SCOPED:
// a rung's swing only counts if it was printed during the delivery
// window (since the curve's POI was born) AND its reclaim level sits
// on the arrival side. This is the scoping FALCON's freeze dropped.
//------------------------------------------------------------------
void O_FreezeInventory(const int ci)
{
   int d=g_cv[ci].orient;
   double px=gClose[1];
   g_cv[ci].legCount=0; g_cv[ci].topLegRung=-1;
   int poiBornTime=(int)TimeCurrent()- (g_bar-g_cv[ci].bornBar)*PeriodSeconds(InpOperatingTF)
                   - 96*3600; // delivery window: curve birth minus up to 4 days of approach
   for(int k=0;k<NRUNG;k++)
   {
      g_cv[ci].rungState[k]=RG_NOLEG; g_cv[ci].legLevel[k]=0;
      g_cv[ci].legTfAtr[k]=(g_rung[k].valid? g_rung[k].atr:0);
      g_cv[ci].pendingBar[k]=0;
      if(!g_rung[k].valid) continue;
      double sh=g_rung[k].swingHi, sl=g_rung[k].swingLo;
      if(sh<=0||sl<=0||sh<=sl) continue;
      double lvl=(d==DIR_LONG? sh:sl);
      int    lvlTime=(d==DIR_LONG? g_rung[k].swingHiBarTime : g_rung[k].swingLoBarTime);
      if(!O_Beyond(lvl,px,d)) continue;              // must sit ahead in the turn dir
      if(lvlTime>0 && lvlTime<poiBornTime) continue; // stale swing = not a delivery leg
      g_cv[ci].rungState[k]=RG_INTACT;
      g_cv[ci].legLevel[k]=lvl;
      g_cv[ci].legCount++; g_cv[ci].topLegRung=k;
   }
   // expected shifts: DEDUCED — climb legs + the top leg's confirm.
   // floor 2 (failure-swing expression: establish + confirm)
   g_cv[ci].expectedShifts=(int)MathMax(2,g_cv[ci].legCount+1);
}

//------------------------------------------------------------------
// SPAWN — identical primitive for POI roots and 4th-shift children
//------------------------------------------------------------------
int O_CvSpawn(const int orient,const double anchor,const double bot,const double top,
              const int parentId,const int depth,const int poiIdx)
{
   int ci=O_CvAlloc();
   OCurve c; ZeroMemory(c);
   c.active=true; c.id=++g_cvSeq; c.orient=orient; c.poiIdx=poiIdx;
   c.zoneTop=top; c.zoneBot=bot; c.anchor=anchor;
   c.bornBar=g_bar; c.parentId=parentId; c.childId=-1; c.depth=depth;
   c.topLegRung=-1; c.targetPool=-1; c.strikeState=SK_FIRST_STRIKE;
   c.mirrorId=-1; c.isMirror=false; c.candN=0; c.candHit=-1;
   c.excurExtreme=0; c.excurBreakWick=0;
   c.status=CS_BUILDING;
   g_cv[ci]=c;
   O_FreezeInventory(ci);
   return(ci);
}

// v0.2 forward prototypes (defined after the curve engine)
bool O_AtReturnZone(const int ci,const double px,const double atr,int &hit);
void O_FreezeBuildLegs(const int ci);
void O_SpawnMirror(const int ci);
bool O_PoolNearAny(const double price,const double tol);
void O_TimeCycles();
bool O_TemporalPermits(const int dir,string &why);
string O_TimeCycleString();

//------------------------------------------------------------------
// LAW 5 — the verdict ladder. Body-close beyond = PENDING (hypothesis).
// Retest within eps that holds = HELD (shift banked). Reclose against
// = reverts to INTACT and publishes rejection evidence to the mirror.
//------------------------------------------------------------------
void O_RejectEvidence(const double lvl,const int againstOrient);

void O_VerdictLadder(const int ci)
{
   int d=g_cv[ci].orient;
   double body1=gClose[1];

   for(int k=0;k<NRUNG;k++)
   {
      if(g_cv[ci].legLevel[k]<=0) continue;
      double lvl=g_cv[ci].legLevel[k];
      double eps=MathMax(g_cv[ci].legTfAtr[k],g_phys.atr)*InpVerdictEps;

      if(g_cv[ci].rungState[k]==RG_INTACT)
      {
         if(O_Beyond(body1,lvl,d))                       // BODY close beyond
         { g_cv[ci].rungState[k]=RG_PENDING; g_cv[ci].pendingBar[k]=g_bar; }
      }
      else if(g_cv[ci].rungState[k]==RG_PENDING)
      {
         // rejection: body recloses on the wrong side -> hypothesis dead
         if(O_Beyond(lvl,body1,d))
         { g_cv[ci].rungState[k]=RG_INTACT; g_cv[ci].pendingBar[k]=0;
           O_RejectEvidence(lvl,d); continue; }
         // verdict: price returned to within eps and CLOSED on the turn side
         double nearSide=(d==DIR_LONG? gLow[1] : gHigh[1]);
         bool touched=(MathAbs(nearSide-lvl)<=eps)||(d==DIR_LONG? gLow[1]<=lvl+eps&&gLow[1]>=lvl-eps
                                                                 : gHigh[1]>=lvl-eps&&gHigh[1]<=lvl+eps);
         bool holds  =O_Beyond(body1,lvl,d);
         if(touched && holds)
         { g_cv[ci].rungState[k]=RG_HELD; g_cv[ci].shiftCount++; }
         // stale pending folds back (the market ran without examining it —
         // that rung's verdict never rendered; do NOT bank it)
         else if(g_bar-g_cv[ci].pendingBar[k]>InpPendingMaxBars)
         { g_cv[ci].rungState[k]=RG_INTACT; g_cv[ci].pendingBar[k]=0; }
      }
   }

   // establishing shift: in-zone CHoCH in the orient direction, LATCHED once
   if(!g_cv[ci].establishBanked && O_AtZone(g_cv[ci],gClose[1],g_phys.atr)
      && g_struct.choch==d)
   { g_cv[ci].establishBanked=true; g_cv[ci].shiftCount++; }

   // SOS: announced on top-leg PENDING, EARNED on top-leg HELD.
   // SOS is never shift 1 (needs >=2 banked, per spec Chart 7).
   int tl=g_cv[ci].topLegRung;
   if(tl>=0)
   {
      if(!g_cv[ci].sosAnnounced && g_cv[ci].rungState[tl]>=RG_PENDING && g_cv[ci].shiftCount>=1)
      { g_cv[ci].sosAnnounced=true;
        // ontology: pullbacks mitigate the breakout candle's WICK, not the deep zone
        g_cv[ci].excurBreakWick=(d==DIR_LONG? gLow[1]:gHigh[1]); }
      if(!g_cv[ci].sosEarned && g_cv[ci].rungState[tl]==RG_HELD)
         g_cv[ci].sosEarned=true;
   }
   else
   {  // no delivery legs (deep compression) — failure-swing expression:
      // establishing + one HELD micro event stands in for SOS
      if(!g_cv[ci].sosAnnounced && g_cv[ci].shiftCount>=1)
      { g_cv[ci].sosAnnounced=true;
        g_cv[ci].excurBreakWick=(d==DIR_LONG? gLow[1]:gHigh[1]); }
      if(!g_cv[ci].sosEarned    && g_cv[ci].shiftCount>=2) g_cv[ci].sosEarned=true;
   }

   // DEATH SIGNAL (ontology) — alternative confirm for MIRROR campaigns:
   // opposing shifts banked + CHoCH in the mirror's direction + a stop
   // cluster (EQ/ROUND pool) at the extreme = the prior move is dead.
   if(g_cv[ci].isMirror && !g_cv[ci].confirmDone)
   {
      if(g_cv[ci].shiftCount>=2 && g_struct.choch==d
         && O_PoolNearAny(g_cv[ci].anchor,g_phys.atr*1.5))
         g_cv[ci].confirmDone=true;
   }
}

// a rung rejection at `lvl` is confirmed evidence FOR the nearest opposing
// curve whose arena contains that level: credit its cleaning (discharge).
void O_RejectEvidence(const double lvl,const int againstOrient)
{
   int best=-1; double bd=DBL_MAX;
   for(int i=0;i<MAX_CURVE;i++)
   {
      if(!g_cv[i].active||g_cv[i].status==CS_DEAD) continue;
      if(g_cv[i].orient!=-againstOrient) continue;
      if(!O_InArena(g_cv[i],lvl,g_phys.atr)) continue;
      double d=MathAbs(g_cv[i].anchor-lvl);
      if(d<bd){bd=d;best=i;}
   }
   if(best>=0) g_cv[best].energyLedger-=InpDischargeSweep*0.5;
}

//------------------------------------------------------------------
// LAW 7 — the energy ledger: local, signed, revocable.
//------------------------------------------------------------------
void O_EnergyLedger(const int ci)
{
   double px=gClose[1], atr=g_phys.atr;
   if(!O_InArena(g_cv[ci],px,atr)) return;          // LOCALITY: outside arena = no evidence

   int d=g_cv[ci].orient;
   // charge: displacement in the ARRIVAL direction (into the zone)
   bool arrImp=(d==DIR_LONG? g_phys.bearImpulse : g_phys.bullImpulse);
   if(arrImp || g_phys.displacement>InpDispThresh*1.4)
   {
      double chg=g_phys.displacement*InpChargeScale;
      // participant-interference scaling: displacement inside the 61.8-70.5
      // band of the delivery leg charges less (manipulation, not terminal)
      if(g_cv[ci].poiIdx>=0 && g_poi[g_cv[ci].poiIdx].delivOrigin>0)
      {
         double a=g_poi[g_cv[ci].poiIdx].delivOrigin, b=g_cv[ci].anchor;
         double f1=a+(b-a)*InpFib618, f2=a+(b-a)*InpFib705;
         if(px>=MathMin(f1,f2)&&px<=MathMax(f1,f2)) chg*=InpManipBandScale;
      }
      bool towardZone=(d==DIR_LONG? g_phys.velocity<0 : g_phys.velocity>0);
      if(towardZone) g_cv[ci].energyLedger+=chg;
   }
   // discharge: rotation at the zone (overlapping, low-displacement bar)
   if(O_AtZone(g_cv[ci],px,atr) && g_phys.displacement<InpDispThresh*0.8)
      g_cv[ci].energyLedger-=InpDischargeRot;
   // discharge: a pool swept THIS bar inside the arena, on the arrival side
   if(g_lastSweepBar==g_bar)
   {
      bool favSide=(d==DIR_LONG? g_lastSweepSide<0 : g_lastSweepSide>0);
      if(favSide) g_cv[ci].energyLedger-=InpDischargeSweep;
   }
   if(g_cv[ci].energyLedger<-6.0) g_cv[ci].energyLedger=-6.0;   // bounded

   // LAW 6: arrival-side debt
   double zNear=(d==DIR_LONG? MathMin(g_cv[ci].zoneTop,g_cv[ci].zoneBot)
                            : MathMax(g_cv[ci].zoneTop,g_cv[ci].zoneBot));
   double zFar =(d==DIR_LONG? MathMin(g_cv[ci].zoneTop,g_cv[ci].zoneBot)
                            : MathMax(g_cv[ci].zoneTop,g_cv[ci].zoneBot));
   g_cv[ci].arrivalDebt=O_ArrivalDebt(zNear,zFar,d,atr*InpArenaATR*0.8);

   // READY is a present-tense fact, and REVOCABLE
   g_cv[ci].turnReady=(g_cv[ci].energyLedger<=0.0 && g_cv[ci].arrivalDebt==0);
}

//------------------------------------------------------------------
// RECURSION — the 4th shift is a child curve anchored at the PARENT
// POI's C4 precision sub-zone (S4: the entry is a curve).
// CHART EVIDENCE (images 3-5): the refuel is NOT a shallow HTF
// higher-low near the SOS break — it is the full round-trip. The
// child is born only when price has LEFT the arena after SOS and
// RETURNED to the zone itself. The shallow shelves at the top are
// induction, not the confirm.
// FU-RESPECT MERGE (Principle 9): a child retrace that holds the
// parent flip credits the parent — no new campaign, count preserved.
//------------------------------------------------------------------
void O_SpawnChild(const int ci)
{
   if(g_cv[ci].depth>=MAX_DEPTH||g_cv[ci].childId>0) return;
   if(!g_cv[ci].sosAnnounced) return;
   if(!g_cv[ci].excursedSinceSOS) return;                       // must have LEFT first
   double px=gClose[1], atr=g_phys.atr;
   int hit=-1;
   if(!O_AtReturnZone(ci,px,atr,hit)) return;                   // RETURNED to a candidate/zone
   double anch=(hit>=0? g_cv[ci].cand[hit]
               : (g_cv[ci].poiIdx>=0? g_poi[g_cv[ci].poiIdx].precision
                                    : (g_cv[ci].zoneTop+g_cv[ci].zoneBot)*0.5));
   g_cv[ci].candHit=hit;
   int cj=O_CvSpawn(g_cv[ci].orient,anch,anch-atr*0.6,anch+atr*0.6,
                    g_cv[ci].id,g_cv[ci].depth+1,g_cv[ci].poiIdx);
   // the child runs the SAME orientation (the refuel builds the same
   // turn on a smaller scale — image 6: 5M BOS + shifts 1,2,3, its own
   // fresh count); its completion is the parent's confirm.
   g_cv[ci].childId=g_cv[cj].id;
   g_cv[ci].recursionsSinceStrike++;
}

void O_ChildConfirms(const int ci)
{
   if(g_cv[ci].childId<=0) return;
   int cj=O_CvById(g_cv[ci].childId);
   if(cj<0) return;
   if(g_cv[cj].status==CS_COMPLETE) g_cv[ci].confirmDone=true;
   // FU-respect merge: child's retrace held the parent FU/flip band
   if(!g_cv[ci].confirmDone && g_fu.active && g_fu.dir==g_cv[ci].orient)
   {
      bool respected=(g_cv[ci].orient==DIR_LONG? gLow[1]>g_fu.zoneBot : gHigh[1]<g_fu.zoneTop);
      if(respected && g_cv[cj].shiftCount>=1) g_cv[ci].confirmDone=true;
   }
}

//------------------------------------------------------------------
// strike history: first strike vs entry cycle (F16's liquidation line)
//------------------------------------------------------------------
void O_StrikeHistory(const int ci)
{
   double px=gClose[1], atr=g_phys.atr;
   bool at=O_AtZone(g_cv[ci],px,atr);
   bool inArena=O_InArena(g_cv[ci],px,atr);

   // excursion tracking (drives child spawn + strike counting)
   if(!inArena)
   {
      g_cv[ci].awayFromArena=true;
      if(g_cv[ci].sosAnnounced && !g_cv[ci].excursedSinceSOS)
      { g_cv[ci].excursedSinceSOS=true;
        g_cv[ci].excurExtreme=px;
        O_FreezeBuildLegs(ci); }          // build-leg candidates freeze HERE
      if(g_cv[ci].excursedSinceSOS)
         g_cv[ci].excurExtreme=(g_cv[ci].orient==DIR_LONG
            ? MathMax(g_cv[ci].excurExtreme,gHigh[1])
            : MathMin(g_cv[ci].excurExtreme,gLow[1]));
   }
   if(at)
   {
      if(g_cv[ci].firstContactBar==0)
      { g_cv[ci].firstContactBar=g_bar; g_cv[ci].strikeCount=1; }
      else if(g_cv[ci].awayFromArena)
         g_cv[ci].strikeCount++;                 // a RETURN after a true excursion
      g_cv[ci].awayFromArena=false;
      g_cv[ci].dwellBars=g_bar-g_cv[ci].firstContactBar;
   }
   // deduction: compression scales the dwell expectation (÷ per regime)
   double compScale=1.0+g_phys.compression/50.0;      // 1..3
   int expectDwell=(int)MathMax(4.0,InpDwellBaseline/compScale);
   bool countAdvanced=(g_cv[ci].shiftCount>=2)||g_cv[ci].sosAnnounced;
   bool energyOk=(g_cv[ci].energyLedger<=0);
   if(!countAdvanced && !energyOk && g_cv[ci].dwellBars<expectDwell)
        g_cv[ci].strikeState=SK_FIRST_STRIKE;
   else if(countAdvanced && g_cv[ci].turnReady)
        g_cv[ci].strikeState=SK_ENTRY_CYCLE;
   else g_cv[ci].strikeState=SK_BUILDING;
}

//------------------------------------------------------------------
// resolve status + LAW-6 target
//------------------------------------------------------------------
bool O_CvInvalid(const int ci)
{
   double px=gClose[1], atr=g_phys.atr;
   if(g_cv[ci].orient==DIR_LONG)
      return(px<MathMin(g_cv[ci].zoneBot,g_cv[ci].zoneTop)-atr*InpInvalidateATR);
   return(px>MathMax(g_cv[ci].zoneBot,g_cv[ci].zoneTop)+atr*InpInvalidateATR);
}
void O_CvTarget(const int ci)
{
   // hand-off law first: nearest OPPOSING curve holding a partial count
   int best=-1; double bd=DBL_MAX; double px=gClose[1];
   for(int i=0;i<MAX_CURVE;i++)
   {
      if(!g_cv[i].active||i==ci) continue;
      if(g_cv[i].orient!=-g_cv[ci].orient) continue;
      if(g_cv[i].status==CS_DEAD||g_cv[i].shiftCount<1) continue;
      bool ahead=(g_cv[ci].orient==DIR_LONG? g_cv[i].anchor>px : g_cv[i].anchor<px);
      if(!ahead) continue;
      double d=MathAbs(g_cv[i].anchor-px);
      if(d<bd){bd=d;best=i;}
   }
   if(best>=0){ g_cv[ci].campTarget=g_cv[best].anchor; g_cv[ci].targetPool=-1; return; }
   int p=O_NearestDebt(px,g_cv[ci].orient,InpPoolMinWeight);
   g_cv[ci].campTarget=(p>=0? g_pool[p].price:0); g_cv[ci].targetPool=p;
}
void O_CvResolve(const int ci)
{
   double px=gClose[1], atr=g_phys.atr;
   bool at=O_AtZone(g_cv[ci],px,atr);
   bool needsChild=(g_cv[ci].depth<MAX_DEPTH && g_cv[ci].topLegRung>=1);
   bool confirmed=g_cv[ci].confirmDone||!needsChild;
   if(g_cv[ci].sosEarned && confirmed && g_cv[ci].turnReady){ g_cv[ci].status=CS_COMPLETE; return; }
   if(at && g_cv[ci].turnReady){ g_cv[ci].status=CS_READY; return; }
   if(g_cv[ci].sosAnnounced && !g_cv[ci].sosEarned){ g_cv[ci].status=CS_SOSLOCK; return; }
   if(!at){ g_cv[ci].status=CS_DORMANT; return; }
   g_cv[ci].status=CS_BUILDING;
}

//------------------------------------------------------------------
// CURVE ENGINE master: spawn at valid POIs only, run every curve
// through the one primitive, resolve owners.
//------------------------------------------------------------------
int g_ownerLong=-1, g_ownerShort=-1;

void O_CurveEngine()
{
   double px=gClose[1], atr=MathMax(g_phys.atr,1e-10);

   // SPAWN — only at POIs that passed the 4 criteria (S1 discipline)
   for(int i=0;i<MAX_POI;i++)
   {
      if(!g_poi[i].active||!g_poi[i].valid) continue;
      bool exists=false;
      for(int j=0;j<MAX_CURVE;j++)
         if(g_cv[j].active&&g_cv[j].poiIdx==i&&g_cv[j].depth==0&&g_cv[j].status!=CS_DEAD)
         { exists=true; break; }
      if(!exists)
         O_CvSpawn(g_poi[i].dir,(g_poi[i].top+g_poi[i].bot)*0.5,
                   g_poi[i].bot,g_poi[i].top,-1,0,i);
   }

   // RUN
   for(int i=0;i<MAX_CURVE;i++)
   {
      if(!g_cv[i].active) continue;
      g_cv[i].ageBars++;
      if(O_CvInvalid(i)||g_cv[i].ageBars>InpCurveMaxAge)
      { g_cv[i].active=false; g_cv[i].status=CS_DEAD; continue; }
      O_VerdictLadder(i);      // LAW 5
      O_EnergyLedger(i);       // LAW 7 + LAW 6 debt
      O_SpawnChild(i);         // recursion (refuel builder at the return)
      O_SpawnMirror(i);        // v0.2: the excursion extreme is a curve too —
                               // it runs the same protocol in mirror and its
                               // completion IS the hand-off (charts 4-5 marks)
      O_ChildConfirms(i);      // + Principle 9 merge
      O_StrikeHistory(i);      // first strike vs entry cycle
      O_CvTarget(i);           // LAW 6 target / hand-off
      O_CvResolve(i);
   }

   // OWNERSHIP (LAW 8: one answer per orientation — nearest live at zone)
   g_ownerLong=-1; g_ownerShort=-1;
   double bl=DBL_MAX,bs=DBL_MAX;
   for(int i=0;i<MAX_CURVE;i++)
   {
      if(!g_cv[i].active||g_cv[i].status==CS_DEAD) continue;
      if(!O_AtZone(g_cv[i],px,atr)) continue;
      double d=MathAbs(g_cv[i].anchor-px);
      if(g_cv[i].orient==DIR_LONG &&d<bl){bl=d;g_ownerLong=i;}
      if(g_cv[i].orient==DIR_SHORT&&d<bs){bs=d;g_ownerShort=i;}
   }
}

//==================================================================
// 12. SYSTEM 4 — EMERGENCE + ENTRY COMPOSER (the entry is a curve)
//==================================================================
struct ODecision
{
   bool   entryActive;
   int    dir;
   int    entryClass;           // EN_REFINED / EN_AGGRESSIVE
   int    curveIdx, poiIdx;
   double entryPx, stopPx, tp1, tp2;
   double riskMult;             // 1.0 refined / 0.5 aggressive / x0.5 counter-day
   string why;                  // human-readable law trail (S5 audit)
};
ODecision g_dec;

void O_ComposeStops(const int ci,ODecision &dc)
{
   double atr=g_phys.atr;
   int d=dc.dir;
   OPOI poi; bool hasPoi=(dc.poiIdx>=0);
   if(hasPoi) poi=g_poi[dc.poiIdx];

   if(dc.entryClass==EN_REFINED)
   {
      // entry at the C4 precision level; STOP BEYOND THE FU WICK ONLY
      dc.entryPx=(hasPoi? poi.precision : g_cv[ci].anchor);
      double wick=(g_fu.active&&g_fu.dir==d? g_fu.tip
                   : (d==DIR_LONG? MathMin(g_cv[ci].zoneBot,dc.entryPx) : MathMax(g_cv[ci].zoneTop,dc.entryPx)));
      dc.stopPx=(d==DIR_LONG? wick-atr*InpStopBufATR : wick+atr*InpStopBufATR);
   }
   else
   {
      // aggressive: at market, stop beyond the zone far side
      dc.entryPx=gClose[1];
      dc.stopPx=(d==DIR_LONG? MathMin(g_cv[ci].zoneBot,g_cv[ci].zoneTop)-atr*InpAggStopATR
                            : MathMax(g_cv[ci].zoneBot,g_cv[ci].zoneTop)+atr*InpAggStopATR);
   }
   // LAW-6 target order: TP1 nearest opposing pool; TP2 the campaign target
   int p1=O_NearestDebt(dc.entryPx,d,InpPoolMinWeight*0.6);
   dc.tp1=(p1>=0? g_pool[p1].price : dc.entryPx+(d==DIR_LONG? atr*3.0:-atr*3.0));
   dc.tp2=(g_cv[ci].campTarget!=0? g_cv[ci].campTarget
          : dc.entryPx+(d==DIR_LONG? atr*6.0:-atr*6.0));
   // degenerate protection
   if(d==DIR_LONG  && dc.tp1<=dc.entryPx) dc.tp1=dc.entryPx+atr*2.0;
   if(d==DIR_SHORT && dc.tp1>=dc.entryPx) dc.tp1=dc.entryPx-atr*2.0;
}

void O_DecReset()
{
   g_dec.entryActive=false; g_dec.dir=DIR_NONE; g_dec.entryClass=EN_NONE;
   g_dec.curveIdx=-1; g_dec.poiIdx=-1;
   g_dec.entryPx=0; g_dec.stopPx=0; g_dec.tp1=0; g_dec.tp2=0;
   g_dec.riskMult=1.0; g_dec.why="";
}
void O_Emergence()
{
   O_DecReset();

   int owners[2]; owners[0]=g_ownerLong; owners[1]=g_ownerShort;
   for(int oi=0;oi<2;oi++)
   {
      int ci=owners[oi];
      if(ci<0) continue;
      OCurve c=g_cv[ci];
      if(c.depth>0) continue;                       // roots decide; children time
      int d=c.orient;

      // THE FOUR-LAW CONJUNCTION (no veto stack — four readings + context)
      bool atZone   = O_AtZone(c,gClose[1],g_phys.atr);           // INV1 location
      bool owed     = c.sosAnnounced && (c.shiftCount<c.expectedShifts+1);
      bool ready    = c.turnReady;                                 // LAW 7 + LAW 6
      bool needsChild=(c.depth<MAX_DEPTH && c.topLegRung>=1);
      bool confirm  = c.confirmDone || !needsChild;
      bool cycle    = (c.strikeState==SK_ENTRY_CYCLE);             // never the first strike
      bool dayOK    = O_DayPermits(d,c.sosEarned,c.confirmDone);   // S3 asymmetric evidence

      if(!(atZone&&owed&&ready&&confirm&&cycle&&dayOK)) continue;

      // entry class from the CHILD's own state (compression expresses here)
      int cls=EN_AGGRESSIVE;
      int cj=O_CvById(c.childId);
      bool childRefined=(cj>=0 && g_cv[cj].shiftCount>=1 && g_fu.active && g_fu.dir==d
                         && g_bar-g_fu.bornBar<=20);
      if(childRefined) cls=EN_REFINED;

      g_dec.entryActive=true;
      g_dec.dir=d; g_dec.entryClass=cls;
      g_dec.curveIdx=ci; g_dec.poiIdx=c.poiIdx;
      g_dec.riskMult=(cls==EN_REFINED? 1.0:0.5);
      if(InpUseDayContext && g_day.dayType!=DAY_UNKNOWN && g_day.dayType!=DAY_ONESIDED)
      { int dd=(g_day.dayType==DAY_BULL? DIR_LONG:DIR_SHORT);
        if(d!=dd) g_dec.riskMult*=InpCounterRiskMult; }
      O_ComposeStops(ci,g_dec);

      g_dec.why=StringFormat("curve#%d %s shifts=%d/%d sosE=%d conf=%d led=%.1f debt=%d strike=%s day=%d cls=%s",
                 c.id,(d==DIR_LONG?"L":"S"),c.shiftCount,c.expectedShifts,
                 (int)c.sosEarned,(int)confirm,c.energyLedger,c.arrivalDebt,
                 (c.strikeState==SK_ENTRY_CYCLE?"CYCLE":c.strikeState==SK_BUILDING?"BUILD":"STRIKE"),
                 g_day.dayType,(cls==EN_REFINED?"REF":"AGG"));
      break;                                        // one decision per bar
   }
}

//==================================================================
// 13. SYSTEM 5a — REFLEX LAYER (spinal cord: never reasoned around)
//==================================================================
double   g_dayStartEq=0, g_weekStartEq=0;
int      g_dayOfYear=-1, g_weekNum=-1;
datetime g_lastStopTime=0;
bool     g_haltDay=false; double g_sizeMult=1.0;

void O_ReflexRollover()
{
   MqlDateTime dt; TimeToStruct(TimeCurrent(),dt);
   if(dt.day_of_year!=g_dayOfYear)
   { g_dayOfYear=dt.day_of_year; g_dayStartEq=AccountInfoDouble(ACCOUNT_EQUITY); g_haltDay=false; }
   int wk=(int)(dt.day_of_year/7);
   if(wk!=g_weekNum)
   { g_weekNum=wk; g_weekStartEq=AccountInfoDouble(ACCOUNT_EQUITY); g_sizeMult=1.0; }
}
bool O_ReflexBlocksEntry(string &reason)
{
   double eq=AccountInfoDouble(ACCOUNT_EQUITY);
   if(g_dayStartEq>0 && eq<=g_dayStartEq*(1.0-InpDailyLossPct/100.0))
   { g_haltDay=true; reason="daily loss halt"; return(true); }
   if(g_haltDay){ reason="daily halt latched"; return(true); }
   if(g_weekStartEq>0 && eq<=g_weekStartEq*(1.0-InpWeeklyLossPct/100.0)) g_sizeMult=0.5;
   if(g_lastStopTime>0 && TimeCurrent()-g_lastStopTime<InpRevengeMinutes*60)
   { reason="revenge timer"; return(true); }
   if(g_dec.poiIdx>=0 && g_poi[g_dec.poiIdx].frozen)
   { reason="POI frozen (3 stops)"; return(true); }
   int open=0;
   for(int i=PositionsTotal()-1;i>=0;i--)
   { ulong tk=PositionGetTicket(i);
     if(PositionSelectByTicket(tk)&&PositionGetInteger(POSITION_MAGIC)==InpMagic) open++; }
   if(open>=InpMaxPositions){ reason="max positions"; return(true); }
   return(false);
}

//==================================================================
// 14. SYSTEM 4b — EXECUTION + MANAGEMENT
//==================================================================
struct OTradeMemo { ulong ticket; int poiIdx; double entry,stop,tp1,tp2,lots; int dir,cls; bool partialDone; };
OTradeMemo g_open[8]; int g_openCount=0;

double O_Lots(const double entry,const double stop,double riskMult)
{
   double eq=AccountInfoDouble(ACCOUNT_EQUITY);
   double riskUsd=MathMax(eq*(InpRiskPct/100.0)*riskMult*g_sizeMult, InpMinAbsRisk);
   double tickV=SymbolInfoDouble(_Symbol,SYMBOL_TRADE_TICK_VALUE);
   double tickS=SymbolInfoDouble(_Symbol,SYMBOL_TRADE_TICK_SIZE);
   double dist=MathAbs(entry-stop);
   if(dist<=0||tickV<=0||tickS<=0) return(0);
   double lots=riskUsd/((dist/tickS)*tickV);
   double minL=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_MIN);
   double stp =SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_STEP);
   lots=MathFloor(lots/stp)*stp;
   return(MathMax(lots,minL));
}

void O_Execute()
{
   if(!g_dec.entryActive) return;
   string blk="";
   if(O_ReflexBlocksEntry(blk)){ O_Journal("BLOCKED",blk); return; }

   double lots=O_Lots(g_dec.entryPx,g_dec.stopPx,g_dec.riskMult);
   if(lots<=0){ O_Journal("BLOCKED","lot calc"); return; }

   if(InpShadowMode){ O_Journal("SHADOW_ENTRY",g_dec.why); return; }

   bool ok=(g_dec.dir==DIR_LONG)
      ? otrade.Buy (lots,_Symbol,0.0,g_dec.stopPx,0.0,"OPTIMUS")
      : otrade.Sell(lots,_Symbol,0.0,g_dec.stopPx,0.0,"OPTIMUS");
   if(ok)
   {
      ulong tk=otrade.ResultOrder();
      if(g_openCount<8)
      { g_open[g_openCount].ticket=tk; g_open[g_openCount].poiIdx=g_dec.poiIdx;
        g_open[g_openCount].entry=g_dec.entryPx; g_open[g_openCount].stop=g_dec.stopPx;
        g_open[g_openCount].tp1=g_dec.tp1; g_open[g_openCount].tp2=g_dec.tp2;
        g_open[g_openCount].dir=g_dec.dir; g_open[g_openCount].cls=g_dec.entryClass;
        g_open[g_openCount].lots=lots; g_open[g_openCount].partialDone=false; g_openCount++; }
      O_Journal("ENTRY",g_dec.why);
   }
}

void O_Manage()
{
   double bid=SymbolInfoDouble(_Symbol,SYMBOL_BID);
   double ask=SymbolInfoDouble(_Symbol,SYMBOL_ASK);
   for(int i=g_openCount-1;i>=0;i--)
   {
      if(!PositionSelectByTicket(g_open[i].ticket))
      {  // closed by SL/TP — detect stop for reflexes
         double px=(g_open[i].dir==DIR_LONG? bid:ask);
         bool wasStop=(g_open[i].dir==DIR_LONG? px<=g_open[i].stop*1.001 : px>=g_open[i].stop*0.999);
         if(wasStop)
         { g_lastStopTime=TimeCurrent();
           if(g_open[i].poiIdx>=0)
           { g_poi[g_open[i].poiIdx].stopsHere++;
             if(g_poi[g_open[i].poiIdx].stopsHere>=InpMaxStopsPerPOI) g_poi[g_open[i].poiIdx].frozen=true; } }
         O_Journal("CLOSED",StringFormat("tk=%I64u",g_open[i].ticket));
         for(int j=i;j<g_openCount-1;j++) g_open[j]=g_open[j+1];
         g_openCount--; continue;
      }
      double cur=(g_open[i].dir==DIR_LONG? bid:ask);
      // TP1: partial + break-even
      bool hit1=(g_open[i].dir==DIR_LONG? cur>=g_open[i].tp1 : cur<=g_open[i].tp1);
      if(hit1 && !g_open[i].partialDone)
      {
         double vol=PositionGetDouble(POSITION_VOLUME);
         double part=MathFloor((vol*InpTP1PartialPct/100.0)/SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_STEP))
                     *SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_STEP);
         if(part>=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_MIN) && part<vol)
            otrade.PositionClosePartial(g_open[i].ticket,part);
         otrade.PositionModify(g_open[i].ticket,g_open[i].entry,PositionGetDouble(POSITION_TP));
         g_open[i].partialDone=true;
         O_Journal("TP1_PARTIAL",StringFormat("tk=%I64u",g_open[i].ticket));
      }
      // TP2: full close
      bool hit2=(g_open[i].dir==DIR_LONG? cur>=g_open[i].tp2 : cur<=g_open[i].tp2);
      if(hit2){ otrade.PositionClose(g_open[i].ticket); continue; }
      // CLOSE WINDOW reflex: force a hard TP distance
      if(g_day.closeWindow)
      {
         double hard=(g_open[i].dir==DIR_LONG? g_open[i].entry+InpHardTPUsd
                                             : g_open[i].entry-InpHardTPUsd);
         bool hitH=(g_open[i].dir==DIR_LONG? cur>=hard : cur<=hard);
         if(hitH) otrade.PositionClose(g_open[i].ticket);
      }
   }
}

//==================================================================
// 15. SYSTEM 5b — CAUSAL AUDIT JOURNAL (shadow + live share one file)
//==================================================================
int g_jrn=INVALID_HANDLE;
void O_JournalInit()
{
   g_jrn=FileOpen("Optimus_Journal.csv",FILE_WRITE|FILE_READ|FILE_CSV|FILE_ANSI,',');
   if(g_jrn!=INVALID_HANDLE)
   { FileSeek(g_jrn,0,SEEK_END);
     if(FileTell(g_jrn)==0)
        FileWrite(g_jrn,"time","bar","event","dir","class","entry","stop","tp1","tp2",
                  "shifts","expected","sosE","confirm","ledger","debt","strike",
                  "dayType","dayCycle","poiC1","poiC2","poiC3","poiC4","detail"); }
}
void O_Journal(const string ev,const string detail)
{
   if(g_jrn==INVALID_HANDLE) return;
   int ci=g_dec.curveIdx, pi=g_dec.poiIdx;
   FileWrite(g_jrn,TimeToString(TimeCurrent(),TIME_DATE|TIME_MINUTES),g_bar,ev,
      g_dec.dir,(g_dec.entryClass==EN_REFINED?"REF":g_dec.entryClass==EN_AGGRESSIVE?"AGG":"-"),
      DoubleToString(g_dec.entryPx,2),DoubleToString(g_dec.stopPx,2),
      DoubleToString(g_dec.tp1,2),DoubleToString(g_dec.tp2,2),
      (ci>=0? g_cv[ci].shiftCount:0),(ci>=0? g_cv[ci].expectedShifts:0),
      (ci>=0? (int)g_cv[ci].sosEarned:0),(ci>=0? (int)g_cv[ci].confirmDone:0),
      (ci>=0? DoubleToString(g_cv[ci].energyLedger,2):"0"),
      (ci>=0? g_cv[ci].arrivalDebt:0),
      (ci>=0? g_cv[ci].strikeState:-1),
      g_day.dayType,g_day.cycle,
      (pi>=0? (int)g_poi[pi].c1_causal:0),(pi>=0? (int)g_poi[pi].c2_freeFed:0),
      (pi>=0? (int)g_poi[pi].c3_belowFlip:0),(pi>=0? (int)g_poi[pi].c4_precision:0),
      detail);
   FileFlush(g_jrn);
}

//==================================================================
// 16. DASHBOARD
//==================================================================
void O_Dashboard()
{
   string s="OPTIMUS v0.1  "+(InpShadowMode?"[SHADOW]":"[LIVE]")+"\n";
   s+=StringFormat("Day: type=%d cycle=%d  TLD=%d THD=%d  closeWin=%d\n",
      g_day.dayType,g_day.cycle,(int)g_day.tldPrinted,(int)g_day.thdPrinted,(int)g_day.closeWindow);
   int nPoi=0,nPoiV=0,nCv=0;
   for(int i=0;i<MAX_POI;i++){ if(g_poi[i].active){nPoi++; if(g_poi[i].valid)nPoiV++;} }
   for(int i=0;i<MAX_CURVE;i++) if(g_cv[i].active&&g_cv[i].status!=CS_DEAD) nCv++;
   s+=StringFormat("POIs: %d (%d valid)   Curves: %d   Pools: %d\n",nPoi,nPoiV,nCv,g_poolCount);
   int ci=(g_ownerLong>=0? g_ownerLong:g_ownerShort);
   if(ci>=0)
   {
      string ladder="";
      for(int k=0;k<NRUNG;k++)
         ladder+=(g_cv[ci].rungState[k]==RG_HELD?"X":g_cv[ci].rungState[k]==RG_PENDING?"?":
                  g_cv[ci].rungState[k]==RG_INTACT?"o":".");
      s+=StringFormat("Owner #%d %s  [%s]  shifts %d/%d  led %.1f  debt %d  %s  st=%d\n",
         g_cv[ci].id,(g_cv[ci].orient==DIR_LONG?"LONG":"SHORT"),ladder,
         g_cv[ci].shiftCount,g_cv[ci].expectedShifts,g_cv[ci].energyLedger,g_cv[ci].arrivalDebt,
         (g_cv[ci].strikeState==SK_ENTRY_CYCLE?"ENTRY-CYCLE":
          g_cv[ci].strikeState==SK_BUILDING?"building":"first-strike"),g_cv[ci].status);
   }
   if(g_dec.entryActive) s+=">> DECISION: "+g_dec.why+"\n";
   Comment(s);
}

//==================================================================
// 17. LIFECYCLE
//==================================================================
int OnInit()
{
   otrade.SetExpertMagicNumber(InpMagic);
   ZeroMemory(g_day); g_day.dayType=DAY_UNKNOWN;
   for(int i=0;i<MAX_POOLS;i++) g_pool[i].active=false;
   for(int i=0;i<MAX_POI;i++)   g_poi[i].active=false;
   for(int i=0;i<MAX_CURVE;i++) g_cv[i].active=false;
   O_JournalInit();
   Print("OPTIMUS v0.1 online — ",(InpShadowMode?"SHADOW":"LIVE"));
   return(INIT_SUCCEEDED);
}
void OnDeinit(const int reason)
{
   if(g_jrn!=INVALID_HANDLE) FileClose(g_jrn);
   Comment("");
}
void OnTick()
{
   if(!O_RefreshSeries()) return;
   if(!O_NewBar()){ O_Manage(); return; }   // manage intra-bar; reason on bar close

   // ---- the organism's one heartbeat, in dependency order ----
   O_Physics();          // body senses
   O_Structure();
   O_FU();
   O_ScanAllRungs();
   O_ReflexRollover();   // S5 spinal cord state
   O_DayEngine();        // S3 circadian (stamps session pools)
   O_PoolFeed();         // S1 perception: the debt book
   O_PoolLifecycle();
   O_POIEngine();        // S1 zones earn validity
   O_CurveEngine();      // S2 comprehension: the four laws
   O_Emergence();        // S4 the decision emerges (no veto stack)
   O_Execute();          // S4 action (shadow-aware)
   O_Manage();
   O_Dashboard();
}
//+==================================================================+

//==================================================================
// 12. SYSTEM 4 — EMERGENCE + ENTRY COMPOSER
//     entryActive is a conjunction of present-tense facts, direction
//     inherited from zone orientation, never voted. The entry class
//     falls out of the CHILD's own state (image 6: 5M BOS + shifts
//     1,2,3 -> refined entry after the child's count).
//==================================================================
struct ODecision
{
   bool   active;
   int    dir, curveIdx, entryClass;
   double entryPx, stopPx, tp1, tp2, hardTP;
   double lots;
   string lawVec;                     // S5 causal law-state vector
};
ODecision g_dec;

string O_RungString(const int ci)
{
   string s="";
   for(int k=0;k<NRUNG;k++)
   {
      string t=(g_cv[ci].rungState[k]==RG_HELD?"H":g_cv[ci].rungState[k]==RG_PENDING?"P":
                g_cv[ci].rungState[k]==RG_INTACT?"i":".");
      s+=O_RUNG_NM[k]+":"+t+(k<NRUNG-1?" ":"");
   }
   return(s);
}

string O_LawVector(const int ci,const int entryClass)
{
   int pi=g_cv[ci].poiIdx;
   string poiBits=(pi>=0? StringFormat("C1%d C2%d C3%d C4%d ind%d",
      g_poi[pi].c1_causal,g_poi[pi].c2_freeFed,g_poi[pi].c3_belowFlip,
      g_poi[pi].c4_precision,g_poi[pi].inducement) : "noPOI");
   return(StringFormat("rungs[%s] shifts=%d/%d sosA=%d sosE=%d conf=%d ledg=%.2f debt=%d "
      +"strike=%d dwell=%d recur=%d | %s | day=%d cyc=%d tld=%d thd=%d | class=%d",
      O_RungString(ci),g_cv[ci].shiftCount,g_cv[ci].expectedShifts,
      g_cv[ci].sosAnnounced,g_cv[ci].sosEarned,g_cv[ci].confirmDone,
      g_cv[ci].energyLedger,g_cv[ci].arrivalDebt,
      g_cv[ci].strikeState,g_cv[ci].dwellBars,g_cv[ci].recursionsSinceStrike,
      poiBits,g_day.dayType,g_day.cycle,g_day.tldPrinted,g_day.thdPrinted,entryClass));
}

int O_EntryClass(const int ci)
{
   // REFINED: the child has run its own count (>=2 shifts, image 6) and an
   // FU in the turn direction has printed at/near the precision level
   if(g_cv[ci].childId>0)
   {
      int cj=O_CvById(g_cv[ci].childId);
      if(cj>=0 && g_cv[cj].shiftCount>=2)
      {
         bool fuOk=(g_fu.active && g_fu.dir==g_cv[ci].orient
                    && g_bar-g_fu.bornBar<60
                    && O_InArena(g_cv[ci],g_fu.tip,g_phys.atr));
         if(fuOk) return(EN_REFINED);
      }
   }
   // AGGRESSIVE: parent protocol complete but the sub-sequence compressed
   // into a failure-swing expression (no refined child printed)
   if(g_cv[ci].sosEarned || (g_cv[ci].sosAnnounced && g_cv[ci].confirmDone))
      return(EN_AGGRESSIVE);
   return(EN_NONE);
}

void O_Emergence()
{
   g_dec.active=false; g_dec.lawVec="";
   double px=gClose[1], atr=g_phys.atr;

   for(int pass=0;pass<2;pass++)
   {
      int ci=(pass==0? g_ownerLong : g_ownerShort);
      if(ci<0) continue;
      int d=g_cv[ci].orient;

      // the four-law conjunction — all present-tense facts
      bool atZone   = O_AtZone(g_cv[ci],px,atr);                    // INV1 location
      bool owed     = g_cv[ci].sosAnnounced
                      && g_cv[ci].shiftCount<=g_cv[ci].expectedShifts+1; // INV3 count live
      bool ready    = g_cv[ci].turnReady;                           // LAW 7 + LAW 6
      bool needsCh  =(g_cv[ci].depth<MAX_DEPTH && g_cv[ci].topLegRung>=1);
      bool confirmed= g_cv[ci].confirmDone||!needsCh;               // INV2 top-leg confirm
      bool cycle    =(g_cv[ci].strikeState==SK_ENTRY_CYCLE);        // never the first strike
      int  ecls     = O_EntryClass(ci);
      bool dayOK    = O_DayPermits(d,g_cv[ci].sosEarned,g_cv[ci].confirmDone);

      if(!(atZone&&owed&&ready&&confirmed&&cycle&&dayOK&&ecls!=EN_NONE)) continue;

      // ---- compose the trade (S4 stop & target laws) ----
      double entry=px, stop=0;
      if(ecls==EN_REFINED)
         stop=(d==DIR_LONG? g_fu.tip-atr*InpStopBufATR : g_fu.tip+atr*InpStopBufATR);   // beyond the FU WICK only
      else
         stop=(d==DIR_LONG? MathMin(g_cv[ci].zoneBot,g_cv[ci].zoneTop)-atr*InpAggStopATR
                          : MathMax(g_cv[ci].zoneBot,g_cv[ci].zoneTop)+atr*InpAggStopATR);
      double stopDist=MathAbs(entry-stop);
      if(stopDist<InpMinAbsRisk) continue;         // geometry floor ($ on gold): sub-floor
                                                   // stops are noise (backtest finding)

      // LAW 6 target order: TP1 nearest opposing pool; TP2 the hand-off target
      int p1=O_NearestDebt(entry,d,InpPoolMinWeight*0.6);
      double tp1=(p1>=0? g_pool[p1].price : entry+(d==DIR_LONG? stopDist*1.5:-stopDist*1.5));
      double tp2=(g_cv[ci].campTarget>0? g_cv[ci].campTarget
                 : entry+(d==DIR_LONG? stopDist*3.0:-stopDist*3.0));
      if(d==DIR_LONG && tp2<=tp1) tp2=tp1+stopDist;
      if(d==DIR_SHORT&& tp2>=tp1) tp2=tp1-stopDist;
      double hardTP=(g_day.closeWindow? entry+(d==DIR_LONG? InpHardTPUsd:-InpHardTPUsd):0);

      // sizing: risk% of equity / stop distance; counter-day + aggressive scale
      double eq=AccountInfoDouble(ACCOUNT_EQUITY);
      double tickV=SymbolInfoDouble(_Symbol,SYMBOL_TRADE_TICK_VALUE);
      double tickS=SymbolInfoDouble(_Symbol,SYMBOL_TRADE_TICK_SIZE);
      double usdPerLotPerUnit=(tickS>0? tickV/tickS : 100.0);
      double riskUsd=eq*InpRiskPct/100.0;
      double lots=riskUsd/(stopDist*usdPerLotPerUnit);
      if(ecls==EN_AGGRESSIVE) lots*=0.5;
      int dayDir=(g_day.dayType==DAY_BULL?DIR_LONG:g_day.dayType==DAY_BEAR?DIR_SHORT:DIR_NONE);
      if(InpUseDayContext && dayDir!=DIR_NONE && d!=dayDir) lots*=InpCounterRiskMult;
      double lmin=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_MIN);
      double lstep=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_STEP);
      lots=MathMax(lmin,MathFloor(lots/lstep)*lstep);

      g_dec.active=true; g_dec.dir=d; g_dec.curveIdx=ci; g_dec.entryClass=ecls;
      g_dec.entryPx=entry; g_dec.stopPx=stop; g_dec.tp1=tp1; g_dec.tp2=tp2;
      g_dec.hardTP=hardTP; g_dec.lots=lots;
      g_dec.lawVec=O_LawVector(ci,ecls);
      return;                                     // one decision per bar
   }
}

//==================================================================
// 13. SYSTEM 5a — REFLEX LAYER (spinal cord: never reasoned around)
//==================================================================
double g_dayStartEq=0, g_weekStartEq=0;
int    g_dayOfYearEq=-1, g_weekNoEq=-1;
datetime g_lastStopTime=0;
bool   g_haltDay=false, g_halfSize=false;

struct OPosMap { ulong posId; int poiIdx; int dir; bool open; };
OPosMap g_pmap[16]; int g_pmapN=0;

void O_ReflexClock()
{
   MqlDateTime dt; TimeToStruct(TimeCurrent(),dt);
   int wk=(int)(dt.day_of_year/7);
   double eq=AccountInfoDouble(ACCOUNT_EQUITY);
   if(dt.day_of_year!=g_dayOfYearEq){ g_dayOfYearEq=dt.day_of_year; g_dayStartEq=eq; g_haltDay=false; }
   if(wk!=g_weekNoEq){ g_weekNoEq=wk; g_weekStartEq=eq; g_halfSize=false; }
   if(g_dayStartEq>0 && eq<=g_dayStartEq*(1.0-InpDailyLossPct/100.0))  g_haltDay=true;
   if(g_weekStartEq>0&& eq<=g_weekStartEq*(1.0-InpWeeklyLossPct/100.0)) g_halfSize=true;
}

double O_OpenRiskPct()
{
   double eq=AccountInfoDouble(ACCOUNT_EQUITY); if(eq<=0) return(0);
   double tickV=SymbolInfoDouble(_Symbol,SYMBOL_TRADE_TICK_VALUE);
   double tickS=SymbolInfoDouble(_Symbol,SYMBOL_TRADE_TICK_SIZE);
   double upl=(tickS>0? tickV/tickS:100.0);
   double r=0;
   for(int i=PositionsTotal()-1;i>=0;i--)
   {
      ulong tk=PositionGetTicket(i);
      if(!PositionSelectByTicket(tk)) continue;
      if(PositionGetInteger(POSITION_MAGIC)!=InpMagic) continue;
      double sl=PositionGetDouble(POSITION_SL), op=PositionGetDouble(POSITION_PRICE_OPEN);
      double vol=PositionGetDouble(POSITION_VOLUME);
      if(sl>0) r+=MathAbs(op-sl)*upl*vol;
   }
   return(r/eq*100.0);
}

int O_PosCount()
{
   int n=0;
   for(int i=PositionsTotal()-1;i>=0;i--)
   { ulong tk=PositionGetTicket(i);
     if(PositionSelectByTicket(tk)&&PositionGetInteger(POSITION_MAGIC)==InpMagic) n++; }
   return(n);
}

bool O_ReflexPermits(string &why)
{
   if(g_haltDay){ why="daily loss halt"; return(false); }
   if(TimeCurrent()-g_lastStopTime<InpRevengeMinutes*60){ why="revenge timer"; return(false); }
   if(O_PosCount()>=InpMaxPositions){ why="max positions"; return(false); }
   if(O_OpenRiskPct()>=InpMaxTotalRiskPct){ why="total risk cap"; return(false); }
   if(g_dec.active && g_dec.curveIdx>=0)
   {
      int pi=g_cv[g_dec.curveIdx].poiIdx;
      if(pi>=0 && g_poi[pi].frozen){ why="POI frozen (3 stops)"; return(false); }
   }
   return(true);
}

// detect closed positions -> stop attribution (POI freeze + revenge timer)
void O_ReflexPositionAudit()
{
   for(int m=0;m<g_pmapN;m++)
   {
      if(!g_pmap[m].open) continue;
      if(PositionSelectByTicket(g_pmap[m].posId)) continue;   // still open
      // closed — pull its net profit from history
      g_pmap[m].open=false;
      if(!HistorySelectByPosition(g_pmap[m].posId)) continue;
      double pnl=0;
      for(int d=0;d<HistoryDealsTotal();d++)
      { ulong dk=HistoryDealGetTicket(d);
        pnl+=HistoryDealGetDouble(dk,DEAL_PROFIT)+HistoryDealGetDouble(dk,DEAL_SWAP)
            +HistoryDealGetDouble(dk,DEAL_COMMISSION); }
      if(pnl<0)
      {
         g_lastStopTime=TimeCurrent();
         int pi=g_pmap[m].poiIdx;
         if(pi>=0)
         { g_poi[pi].stopsHere++;
           if(g_poi[pi].stopsHere>=InpMaxStopsPerPOI) g_poi[pi].frozen=true; }
      }
   }
}

//==================================================================
// 14. EXECUTION + MANAGEMENT
//==================================================================
void O_Execute()
{
   if(!g_dec.active) return;
   string why="";
   if(!O_ReflexPermits(why)){ O_Journal("BLOCKED("+why+")"); return; }

   double lots=g_dec.lots*(g_halfSize?0.5:1.0);
   if(InpShadowMode){ O_Journal("ENTRY_SIGNAL"); return; }

   otrade.SetExpertMagicNumber(InpMagic);
   bool ok=(g_dec.dir==DIR_LONG)
      ? otrade.Buy (lots,_Symbol,0,g_dec.stopPx,g_dec.tp2,"OPT "+(g_dec.entryClass==EN_REFINED?"R":"A"))
      : otrade.Sell(lots,_Symbol,0,g_dec.stopPx,g_dec.tp2,"OPT "+(g_dec.entryClass==EN_REFINED?"R":"A"));
   if(ok)
   {
      ulong posId=otrade.ResultOrder();
      if(g_pmapN<16){ g_pmap[g_pmapN].posId=posId;
                      g_pmap[g_pmapN].poiIdx=g_cv[g_dec.curveIdx].poiIdx;
                      g_pmap[g_pmapN].dir=g_dec.dir; g_pmap[g_pmapN].open=true;
                      g_tp1Done[g_pmapN]=false; g_pmapN++; }
      O_Journal("ENTRY_LIVE");
   }
   else O_Journal("ENTRY_FAIL("+IntegerToString((int)otrade.ResultRetcode())+")");
}

bool g_tp1Done[16];   // parallel to g_pmap

void O_Manage()
{
   for(int i=PositionsTotal()-1;i>=0;i--)
   {
      ulong tk=PositionGetTicket(i);
      if(!PositionSelectByTicket(tk)) continue;
      if(PositionGetInteger(POSITION_MAGIC)!=InpMagic) continue;
      long   typ=PositionGetInteger(POSITION_TYPE);
      int    dir=(typ==POSITION_TYPE_BUY? DIR_LONG:DIR_SHORT);
      double op=PositionGetDouble(POSITION_PRICE_OPEN);
      double sl=PositionGetDouble(POSITION_SL);
      double vol=PositionGetDouble(POSITION_VOLUME);
      double cur=(dir==DIR_LONG? SymbolInfoDouble(_Symbol,SYMBOL_BID):SymbolInfoDouble(_Symbol,SYMBOL_ASK));

      // TP1: nearest opposing pool at entry time approximated by 1.5R — bank
      // 50% + move stop to entry (snXper management)
      double r=MathAbs(op-sl);
      int mi=-1; for(int m=0;m<g_pmapN;m++) if(g_pmap[m].posId==PositionGetInteger(POSITION_IDENTIFIER)) mi=m;
      bool tp1done=(mi>=0? g_tp1Done[mi]:true);
      if(!tp1done && r>0)
      {
         bool hit=(dir==DIR_LONG? cur>=op+r*1.5 : cur<=op-r*1.5);
         if(hit)
         {
            double lstep=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_STEP);
            double part=MathFloor(vol*InpTP1PartialPct/100.0/lstep)*lstep;
            if(part>=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_MIN))
               otrade.PositionClosePartial(tk,part);
            otrade.PositionModify(tk,op,PositionGetDouble(POSITION_TP));
            if(mi>=0) g_tp1Done[mi]=true;
            O_Journal("TP1_BANK");
         }
      }
      // close-window reflex: force a hard TP on anything open into 21:00
      if(g_day.closeWindow)
      {
         double htp=(dir==DIR_LONG? op+InpHardTPUsd : op-InpHardTPUsd);
         double curTP=PositionGetDouble(POSITION_TP);
         bool tighter=(dir==DIR_LONG? (curTP==0||htp<curTP):(curTP==0||htp>curTP));
         if(tighter) otrade.PositionModify(tk,sl,htp);
      }
   }
}

//==================================================================
// 15. SYSTEM 5b — CAUSAL JOURNAL (shadow + live, law-state vector)
//==================================================================
int g_shadowFile=INVALID_HANDLE;

void O_JournalInit()
{
   g_shadowFile=FileOpen("Optimus_Journal.csv",FILE_WRITE|FILE_READ|FILE_CSV|FILE_ANSI,';');
   if(g_shadowFile!=INVALID_HANDLE)
   { FileSeek(g_shadowFile,0,SEEK_END);
     if(FileTell(g_shadowFile)==0)
        FileWrite(g_shadowFile,"time","event","dir","class","price","stop","tp1","tp2","lots","vector"); }
}
void O_Journal(const string ev)
{
   if(g_shadowFile==INVALID_HANDLE) return;
   FileWrite(g_shadowFile,TimeToString(TimeCurrent(),TIME_DATE|TIME_MINUTES),ev,
      (g_dec.dir==DIR_LONG?"LONG":g_dec.dir==DIR_SHORT?"SHORT":"-"),
      (g_dec.entryClass==EN_REFINED?"REFINED":g_dec.entryClass==EN_AGGRESSIVE?"AGGRESSIVE":"-"),
      DoubleToString(g_dec.entryPx,2),DoubleToString(g_dec.stopPx,2),
      DoubleToString(g_dec.tp1,2),DoubleToString(g_dec.tp2,2),
      DoubleToString(g_dec.lots,2),g_dec.lawVec);
   FileFlush(g_shadowFile);
}

//==================================================================
// 16. DASHBOARD
//==================================================================
void O_Dashboard()
{
   string s="OPTIMUS v0.1  "+(InpShadowMode?"[SHADOW]":"[LIVE]")+"\n";
   s+=StringFormat("Day: type=%s cycle=%d tld=%d thd=%d | comp=%.0f atr=%.2f\n",
      (g_day.dayType==DAY_BULL?"BULL":g_day.dayType==DAY_BEAR?"BEAR":
       g_day.dayType==DAY_ONESIDED?"1SIDED":"?"),g_day.cycle,
      g_day.tldPrinted,g_day.thdPrinted,g_phys.compression,g_phys.atr);
   int live=0; for(int i=0;i<MAX_CURVE;i++) if(g_cv[i].active&&g_cv[i].status!=CS_DEAD) live++;
   int pv=0;   for(int i=0;i<MAX_POI;i++)   if(g_poi[i].active&&g_poi[i].valid) pv++;
   s+=StringFormat("Curves live=%d  validPOIs=%d  ownL=%d ownS=%d\n",live,pv,g_ownerLong,g_ownerShort);
   for(int pass=0;pass<2;pass++)
   {
      int ci=(pass==0?g_ownerLong:g_ownerShort);
      if(ci<0) continue;
      s+=StringFormat("%s #%d st=%d [%s] sh=%d/%d sosA=%d sosE=%d cf=%d led=%.1f debt=%d strike=%d tgt=%.2f\n",
         (g_cv[ci].orient==DIR_LONG?"L":"S"),g_cv[ci].id,g_cv[ci].status,
         O_RungString(ci),g_cv[ci].shiftCount,g_cv[ci].expectedShifts,
         g_cv[ci].sosAnnounced,g_cv[ci].sosEarned,g_cv[ci].confirmDone,
         g_cv[ci].energyLedger,g_cv[ci].arrivalDebt,g_cv[ci].strikeState,g_cv[ci].campTarget);
   }
   if(g_dec.active) s+=">> DECISION: "+(g_dec.dir==DIR_LONG?"LONG ":"SHORT ")
      +(g_dec.entryClass==EN_REFINED?"REFINED":"AGGRESSIVE")+"\n";
   Comment(s);
}

//==================================================================
// 17. LIFECYCLE
//==================================================================
int OnInit()
{
   for(int i=0;i<MAX_POOLS;i++) g_pool[i].active=false;
   for(int i=0;i<MAX_POI;i++)   g_poi[i].active=false;
   for(int i=0;i<MAX_CURVE;i++) g_cv[i].active=false;
   for(int i=0;i<16;i++){ g_tp1Done[i]=false; g_pmap[i].open=false; }
   ZeroMemory(g_day); g_day.dayType=DAY_UNKNOWN;
   g_dec.active=false; g_dec.dir=0; g_dec.curveIdx=-1; g_dec.entryClass=0;
   g_dec.entryPx=0; g_dec.stopPx=0; g_dec.tp1=0; g_dec.tp2=0; g_dec.hardTP=0;
   g_dec.lots=0; g_dec.lawVec="";
   O_JournalInit();
   otrade.SetExpertMagicNumber(InpMagic);
   return(INIT_SUCCEEDED);
}

void OnDeinit(const int reason)
{
   if(g_shadowFile!=INVALID_HANDLE) FileClose(g_shadowFile);
   Comment("");
}

void OnTick()
{
   if(!O_RefreshSeries()) return;
   if(!O_NewBar()) return;

   // ---- the organism's single perception->action loop ----
   O_Physics();               // body sense
   O_Structure();             // skeleton
   O_FU();                    // rejection organ
   O_ScanAllRungs();          // multi-TF inventory raw material
   O_PoolFeed();              // S1: perception — the debt book
   O_PoolLifecycle();
   O_DayEngine();             // S3: circadian context
   O_POIEngine();             // S1: zones earn validity
   O_CurveEngine();           // S2: the four laws over one ontology
   O_Emergence();             // S4: decision emerges (never voted)
   O_ReflexClock();           // S5: spinal cord
   O_ReflexPositionAudit();
   O_Execute();               // S4: action (or shadow journal)
   O_Manage();
   O_Dashboard();
}
//+==================================================================+
