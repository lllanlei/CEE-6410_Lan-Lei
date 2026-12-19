$ontext
CEE 6410 - Water Resources Systems Analysis
Example 2.1 from Bishop Et Al Text (https://digitalcommons.usu.edu/ecstatic_all/76/)
Modifies Example 2.1 for the corresponding transportation (vehicle) problem

THE PROBLEM:

A company can produce two vehicles: coupes and minivans. Data are as follows:

                    Coupe        Minivan      Resource availability
Metal               1000         2000         4,000,000
Circuits            4            3            12,000
Days                5            2.5          17,500
Profit/vehicle      $6000        $7000

                Determine the optimal number of each vehicle to produce.

THE SOLUTION:
Uses General Algebraic Modeling System to Solve this Linear Program

David E Rosenberg
david.rosenberg@usu.edu
September 15, 2015
$offtext

* 1. DEFINE the SETS
SETS veh produced /Coup, Minivan/
     res resources /Metal, Circuit, Days/;

* 2. DEFINE input data
PARAMETERS
   c(veh) Objective function coefficients ($ per veh)
         /Coup 6000,
        Minivan 7000 /

   b(res) Right hand constraint values (per resource)
          /Metal 4000000,
           Circuit 12000,
           Days 17500/;

TABLE A(veh,res) Left hand side constraint coefficients
                 Metal    Circuit   Days
 Coup            1000     4         5
 Minivan         2000     3         2.5;


* 3. DEFINE the variables
VARIABLES X(veh) veh produced  (Number)
          VPROFIT  total profit ($);

* Non-negativity constraints
POSITIVE VARIABLES X;

* 4. COMBINE variables and data in equations
EQUATIONS
   PROFIT Total profit ($) and objective function value
   RES_CONSTRAIN(res) Resource Constraints;

PROFIT..                 VPROFIT =E= SUM(veh, c(veh)*X(veh));
RES_CONSTRAIN(res) ..    SUM(veh, A(veh,res)*X(veh)) =L= b(res);


* 5. DEFINE the MODEL from the EQUATIONS
MODEL PRODUCTION /PROFIT, RES_CONSTRAIN/;
*Altnerative way to write (include all previously defined equations)
*MODEL PRODUCTION /ALL/;


* 6. SOLVE the MODEL
* Solve the PRODUCTION model using a Linear Programming Solver (see File=>Options=>Solvers)
*     to maximize VPROFIT
SOLVE PRODUCTION USING LP MAXIMIZING VPROFIT;


* 6. CLick File menu => RUN (F9) or Solve icon and examine solution report in .LST file
