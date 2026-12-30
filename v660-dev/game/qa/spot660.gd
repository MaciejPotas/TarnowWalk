extends CanvasLayer

# Local geometry preview only. Never enters the player scene or writes formal receipts.
# Camera transforms from the complete C119 survey. QA only.
const LW_FRONT=[["twL02-shop",445.58,4.14,-139.34,439.03,4.07,-141.27,54.],["twL02-front", 438.0, 4.34600019454956, -124.0, 435.08957246255875, 7.2436759285277965, -135.64170999249268, 59.0], ["twL02-left", 416.0, 4.4850001335144, -127.0, 425.11107958406603, 7.141463874827071, -134.8094960665087, 59.0], ["twL02-detail", 432.0, 4.37300062179565, -133.0, 430.02721235206917, 5.280482940310627, -144.83672711927463, 43.0]]
const SHOP47=[["E093-front", 416.326995849609, 4.05619192123413, -160.440002441406, 404.9430253539383, 8.093473637318965, -164.2354228072812, 59.0], ["E093-right", 412.898010253906, 4.02925157546997, -151.434005737305, 405.2691230826147, 7.711779011712142, -160.69683902565188, 59.0], ["E093-detail", 410.196990966797, 3.92513227462769, -162.483993530273, 398.81292546032677, 4.5187250868162065, -166.27912890920155, 43.0]]
const RYBNA29=[["DBAB-sign",275.76,6.434,-237.79,270.32,7.36,-233.86,56],["DBAB-cassette",265.94,6.81,-237.453,270.27,7.68,-233.803,39],["DBAB-front", 282.265014648438, 5.96554517745972, -246.309005737305, 273.86762864981296, 9.910366743229865, -237.7367301706835, 59.0], ["DBAB-left", 275.5, 6.17000007629395, -243.600006103516, 268.52514928068814, 11.153848815454662, -233.83519901667017, 78.0], ["DBAB-walowa", 270.100006103516, 6.80000019073486, -244.699996948242, 267.18956848142665, 8.670989629468426, -233.05828947691603, 67.0], ["DBAB-return", 284.21, 6.63, -222.72, 273.48, 11.0, -224.05, 68.0], ["DBAB-oriel", 276.35, 12.88, -240.73, 268.54, 13.4, -233.79, 66.0]]
const GOLD=[["DAC2-walowa",298.6,6.1,-230.73,300.6,11.46,-244.4,71],["DAC2-gate",297.24,5.92,-235.35,299.98,6.06,-244.48,46],["DAC2-corner",277.18,5.68,-233.9,291.5,11.67,-246.2,58],["DAC2-rail",281.87,5.85,-250.54,291.16,8.24,-250.01,56],["DAC2-dormer",296.91,17.23,-234.67,295.8,19.65,-245.49,48]]
const MOS_VIEWS=[
 ["park-se",-188.44,-3.891,64.45,-209.84,-2.14,37.183,37],
 ["park-plates",-205.63,-3.836,41.012,-209.69,-3.607,37.171,31],
 ["park-near",-208.458,-3.658,37.692,-209.73,-3.416,36.741,42],
 ["park-kerb",-213.302,-4.55,23.641,-213.51,-5.491,15.872,51],
 ["park-gap",-211.037,-4.91,23.761,-210.034,-5.371,29.011,61],
 ["park-road",-203.16,-4.56,39.682,-208.569,-4.751,16.414,66],
 ["park-wheels",-207.09,-5.853,23.757,-208.611,-6.123,26.714,46],
 ["park-snow",-207.22,5.91,36.4,-207.4,-6,36,39],
 ["park-over",-208.68,16.3,25.9,-208.92,-6.19,25,79],
 ["park-plan",-207.55,0.93,36.43,-207.56,-6,36.29,53],
 ["park-left",-210.24,-4.31,41.18,-208.3,-5.22,35.63,67],
 ["park-right",-209.18,-4.48,30.5,-207.24,-5.55,36.3,67],
 ["park-walk",-210.21,-4.25,39.86,-212.37,-4.36,29.52,69],
 ["park-foot",-213.72,-4.73,23.7,-212.11,-4.61,35.31,64],
 ["park-front",-201.43,-3.69,35.27,-211.82,-4.13,36.45,51],
 ["park-drive",-203.2,-4.25,44.38,-205.34,-4.35,31.75,65],
 ["park-mark",-203.83,-4.18,37.93,-206.61,-5.81,36.73,48],
 ["park-poles",-194.65,0,45,-205.21,-1.34,26.86,64],
 ["park-context",-199.72,-3.66,49.51,-212,-1.57,33.85,72],
 ["las-front",-200.81,-2.613,14.07,-216.041,-1.56,17.254,53],
 ["las-left",-203.05,-2.871,30.23,-216.,-1.6,17.15,59],
 ["las-right",-205.2,-2.66,2.4,-216.,-1.744,17.15,57],
 ["las-entry",-210.36,-4.915,18.86,-215.46,-4.938,19.94,58],
 ["las-walk",-212.96,-5.04,13.32,-215.46,-4.963,19.271,63],
 ["las-sign",-210.13,-4.79,21.385,-214.863,-4.51,22.882,51],
 ["las-door2",-212.018,-5.19,9.638,-217.36,-5.074,10.957,59],
 ["las-upper",-209.02,-.147,19.04,-215.38,-1.241,19.507,44],
 ["las-roof",-209.484,11.31,9.26,-221.19,1.311,18.234,61],
 ["las-back",-239.2,5.62,13.016,-222.931,1.519,19.12,58],
 ["las-seam",-209.315,-2.4,23.71,-214.456,-1.355,24.78,58],
 ["las-context",-194.91,2.15,32.12,-213.81,.1,24.76,67],
 ["las-step",-213.47,-5.381,19.442,-215.594,-6.181,19.96,45],
 ["las-jamb",-213.81,-4.951,21.127,-215.676,-5.211,19.921,65],
 ["las-canopy",-214.573,-4.737,19.73,-215.375,-3.844,19.927,61],
 ["las-masonry",-211.385,-4.1,14.4,-216.543,-4.544,14.982,48],
 ["las-seam2",-212.106,-5.131,22.69,-214.477,-5.421,24.78,61],
 ["las-ridge",-216.,6.86,14.711,-221.44,4.677,16.732,53],
 ["las-rear-step",-228.03,-4.091,11.849,-227.38,-4.54,14.482,61],
 ["las-yard",-230.14,10.22,5.69,-221.1,1.51,15.209,54],
 ["tower-saj",-184.54,-3.19,96.32,-188.103,-2.62,90.68,56],
 ["tower-hall",-181.57,-3.86,91.54,-183.581,-3.12,88.22,61],
 ["tower-jamb",-186.41,6.12,97.556,-191.602,4.412,92.941,54],
 ["tower-toe",-174.207,-4.042,80.702,-174.681,-5.176,80.381,41],
 ["tower-pharmacy",-188.427,-3.63,98.302,-191.607,-2.671,92.941,52],
 ["tower-return",-170.65,3.55,89.41,-183.55,4.,87.671,49],
 ["tower-sill",-172.,-3.852,83.5,-175.365,-4.526,81.97,36],
 ["tower-10joint",-172.,3.781,88.72,-176.371,4.961,83.28,62],
 ["tower-12joint",-167.,2.81,78.57,-174.791,4.552,80.47,66],
 ["tower-winter",-145,6.12,94,-178,7.63,81,54],
 ["tower-front",-142,7,93,-177,7.44,81.7,51],
 ["tower-left",-165,-3.3,112,-178,6.13,82.04,62],
 ["tower-right",-149,-3.47,56,-178,6.51,78.85,59],
 ["tower-walk",-178,-3.63,61,-174.74,-0.88,81,69],
 ["tower-east",-160,4,64,-178,5.25,74,60],
 ["tower-street",-171,5,109,-183.77,5.53,88.27,60],
 ["tower-short",-174,4.92,48,-185,5.51,67,62],
 ["tower-bow",-158,3.54,64,-178,4.7,74,52],
 ["tower-balcony",-179,6.02,97,-186,6.5,89.94,58],
 ["tower-door",-169,-3.1,84.43,-175,-3.24,82.16,56],
 ["tower-shop",-175,-3.81,91,-182,-3.19,86.84,59],
 ["tower-rib",-167,6.5,85,-175,5.35,82,61],
 ["tower-dome",-161,18.42,88,-175,18.63,82,51],
 ["tower-crown",-168.8,20.24,84.95,-175.74,20.69,82.04,49],
 ["tower-roof",-168,35.81,72,-185.7,14,79,63],
 ["tower-ridge",-190,24.78,63,-188,16.33,75,60],
 ["tower-seam",-185,-3.96,59.7,-188.92,0.17,65.62,74],
 ["tower-seamtop",-184.3,13.21,58.8,-188.43,12.76,65.24,61],
 ["tower-yard",-207,9,80,-191.67,5.99,76,71],
 ["tower-join",-199,17,75,-191.22,14.95,71.67,66],
 ["tower-context",-207,-4.06,50,-181,3.52,69,55],
 ["tower-arch",-169,14.01,69,-177.99,14,74.59,54],
 ["tower-lower",-156,-2.16,74,-178,-2.19,74,41],
 ["sow-winter",-202,-3.98,54,-212.66,-.48,41.31,51],
 ["sow-snow",-212,19,46,-221,4.4,33,57],
 ["sow-front",-228.6,-0.94,55.55,-222.15,-0.97,39.45,51],
 ["sow-left",-240,-4.63,46,-222,-1.15,38,53],
 ["sow-right",-209,-4.27,54,-221,-0.93,39,55],
 ["sow-walk",-231.18,-4.68,37.83,-214,-3.61,42,70],
 ["sow-base",-229,-4.81,41.35,-227.35,-5.22,37.4,47],
 ["sow-pair",-223.88,-1,46.6,-221.54,-1.1,39.66,58],
 ["sow-frieze",-218.97,2.1,46,-216.7,2.11,41.63,48],
 ["sow-corner",-202,-3.98,54,-212.66,-0.48,41.31,51],
 ["sow-balcony",-208,0.59,47,-212.6,1.08,41.33,46],
 ["sow-crest",-209.37,5.74,45.68,-212.6,5.34,41.33,47],
 ["sow-side",-197,-0.52,28.76,-212.73,-0.84,32.4,56],
 ["sow-door",-208.12,-4.58,28.9,-213.24,-4.444,30,53],
 ["sow-yarddoor",-226.386,-4.451,28.831,-227.317,-4.727,31.162,64],
 ["sow-run",-213.492,-4.716,22.435,-211.281,-4.661,34.512,64],
 ["sow-cross",-210,-4.07,42,-212.26,-2.61,31,77],
 ["sow-roof",-212,19,46,-221,4.4,33,57],
 ["sow-back",-230,4,16,-222,.44,32,62],
 ["sow-west",-245,-1.9,33,-231,.35,32.77,64],
 ["sow-context",-191,-3.51,55,-213,-1,40,44],
 ["sow-stacks",-225.17,9.52,25.39,-219.71,5.92,27.28,55],
 ["sow-eaves",-208.69,6.52,41.821,-213.21,4.369,42.28,54],
 ["sow-rake",-237.08,7.54,34.01,-230.95,5.73,32.314,62],
 ["sow-plate",-219.95,-3.05,44.38,-217.57,-2.426,41.169,48],
 ["sow-steps",-214,-4.29,44,-219,-4.87,40.5,68],
 ["four-front",-186.891,5.899,41.37,-196.519,6.385,61.696,64],
 ["four-left",-179.726,-3.93,51.614,-195.85,4.632,62.013,73],
 ["four-right",-202.342,-4.43,41.379,-197.549,4.37,61.208,75],
 ["four-walk",-189.126,-3.87,63.516,-197.549,-1.421,61.208,73],
 ["four-door",-188.26,-3.91,60.237,-190.319,-3.058,64.633,62],
 ["four-number",-188.757,-3.95,63.834,-190.048,-3.236,64.761,61],
 ["four-bay",-182.651,-1.11,58.957,-189.98,4.17,64.174,64],
 ["four-sign",-193.568,1.66,58.946,-190.615,1.54,63.46,57],
 ["four-roof",-199.32,38.867,65.834,-200.035,10.94,67.111,58],
 ["four-context",-179.35,-4.021,58.763,-192.669,0.39,63.519,73],
 ["four-upper",-191.118,7.26,52.303,-196.392,6.991,61.756,63],
 ["four-shop",-192.665,-3.92,57.321,-195.028,-3.73,62.402,61],
 ["four-return",-205.454,-4.21,55.471,-199.485,-2.61,60.202,69],
 ["four-attic",-189.991,14.611,54.829,-195.651,13.946,62.107,63],
 ["four-base",-200.02,-4.084,55.423,-201.145,-3.792,59.316,61],
 ["four-eastsign",-184.939,1.054,63.754,-188.137,1.657,64.963,54],
 ["four-rear",-212.38,12.58,67.6,-201.06,12.09,69.8,56],
 ["four-advert",-188.085,1.187,56.757,-189.787,.949,63.345,53],
 ["four-atticside",-182.983,14.116,64.294,-188.761,14.297,64.626,55],
 ["four-westwalk",-217.131,-4.413,48.665,-201.59,8.483,60.737,71],
 ["four-skylight",-197.03,23.91,56.02,-200.961,15.08,61.459,55],
 ["four-elbow",-211.549,4.27,53.42,-204.168,2.466,58.74,58],
 ["four-sill",-189.338,-4.569,62.274,-190.387,-5.22,64.862,47],
 ["four-brick",-216.4,11.38,57.725,-203.78,12.968,62.4,65],
 ["pair-east",-208.344,-4.19,54.705,-222.77,-3.93,49.547,70],
 ["pair-west",-228.775,-4.857,46.533,-219.775,-4.12,51.313,70],
 ["pair-road",-216.215,-4.278,38.797,-222.58,-1.62,51.145,64],
 ["pair-base",-220.916,-4.897,48.087,-221.995,-5.875,50.979,56],
 ["pair-join",-222.331,-4.219,47.945,-221.908,-.469,51.148,68],
 ["pair-pipe",-221.265,3.54,65.998,-218.914,2.397,63.125,57],
 ["strip-overview",-198.529,12.41,17.465,-216.419,3.093,54.962,61],
 ["strip-sidewalk",-192.456,-3.942,61.89,-213.791,-3.203,53.29,72],
 ["strip-return",-236.829,-4.831,41.97,-207.899,-2.682,56.02,73],
 ["strip-join",-199.765,-3.87,51.713,-204.884,-2.956,57.652,51],
 ["strip-pipe",-207.492,4.007,53.171,-204.436,1.4,57.898,48],
 ["strip-ridge",-231.827,21.926,54.89,-202.573,10.775,62.772,64],
 ["strip-air",-205.09,45.68,39.129,-216.116,1.38,57.922,65],
 ["strip-behind",-221.554,12.649,82.943,-208.025,7.045,63.329,67],
 ["pair-low",-222.0,-.418,70.07,-222.523,-1.993,65.452,64],
 ["pair-yard",-222.776,2.788,73.562,-220.434,2.76,62.459,71],
 ["pair-peak",-215.542,8.225,48.942,-222.468,2.614,57.556,66],
 ["pair-air",-225.635,23.591,52.017,-225.725,.21,56.626,72],
 ["pair-loop",-240.592,-4.682,35.347,-225.83,-2.729,49.226,63],
 ["six-front",-209.021,-1.85,43.38,-213.395,-1.88,54.34,57],
 ["six-left",-200.678,-4.13,49.994,-212.28,-2.17,54.785,64],
 ["six-right",-220.424,-4.48,41.467,-214.138,-2.17,54.043,64],
 ["six-walk",-205.958,-4.16,55.671,-215.066,-3.69,53.673,72],
 ["six-door",-217.237,-4.42,48.995,-218.549,-4.49,52.283,58],
 ["six-bracket",-217.012,-4.52,50.183,-214.573,-3.49,53.245,54],
 ["six-gate",-211.117,-4.32,50.791,-213.209,-4.25,54.414,62],
 ["six-detail",-213.881,-4.55,50.431,-218.317,-4.5,52.16,55],
 ["six-roof",-214.722,26.4,61.766,-215.416,-1.62,63.513,60],
 ["six-mat",-217.481,-4.529,51.354,-218.446,-5.764,52.147,58],
 ["six-iron",-212.421,-4.322,52.834,-213.787,-3.971,54.337,74],
 ["six-fan",-216.39,-3.712,51.26,-214.209,-3.054,53.35,61],
 ["six-context",-192.972,-4.25,49.57,-208.565,-1.95,56.267,62],
 ["six-stack",-210.45,8.35,69.14,-217.04,2.32,62.39,66],
 ["six-upper",-210.01,-0.7,47.153,-213.506,-0.7,54.295,68],
 ["six-shop",-207.213,-4.21,51.8,-208.203,-4.44,56.412,62],
 ["six-return",-220.808,-4.49,49.443,-215.594,-4.17,52.891,73],
 ["eight-front",-229.23,-1.47,30.98,-235.66,-1.58,45.55,63],
 ["eight-left",-216.42,-3.69,44.08,-234.94,-2.11,45.29,66],
 ["eight-right",-249.77,-4.67,28.28,-236.89,-1.72,44.57,63],
 ["eight-walk",-220.63,-4.58,49.94,-228.35,-3.9,48.26,65],
 ["eight-door",-222.99,-4.59,46.94,-224.31,-4.49,49.98,59],
 ["eight-sign",-231.91,-2.05,40.31,-235.45,-.58,45.44,67],
 ["eight-window",-238.9,-2.29,39.3,-241.96,-1.92,43.04,65],
 ["eight-approach",-253.12,-4.92,36.57,-237.88,-3.56,44.81,65],
 ["eight-bracket",-225.92,-3.04,47.73,-225.19,-2.53,49.12,59],
 ["eight-pipes",-246.73,5.08,60.68,-242.04,3.61,58.53,54],
 ["eight-rear",-249.26,-1.39,73.24,-239.73,-1.56,58.03,63],
 ["eight-stack",-219.25,8.48,53.35,-224.31,5.,57.28,56],
 ["eight-roof",-225.2,22.,32.6,-236.,1.,51.,60],
 ["eight-context",-213.8,-3.82,37.74,-232.5,-2.58,46.05,56],
 ["bay-front",-218.5,-4.88,49.94,-226.6,-5.7,46.15,59],
 ["bay-left",-230.8,-5.25,41.01,-226.6,-5.9,46.15,60],
 ["bay-right",-220.5,-4.73,44.08,-226.6,-5.83,46.15,58],
 ["bay-foot",-217.,-4.52,51.60,-226.6,-5.85,46.15,68],
 ["bay-edge",-224.24,-5.64,48.91,-225.67,-6.25,47.23,54],
 ["bay-plan",-226.,26.,44.,-226.,-6.,43.9,68],
 ["bay-corner",-202.71,-5.53,54.86,-191.53,-5.58,60.83,55],
 ["bay-east",-207.9,-5.51,53.01,-204.59,-5.87,55.22,55],
 ["bay-west",-253.12,-6.76,33.66,-257.,-7.15,34.37,58],
 ["bay-north",-221.2,-5.73,44.22,-216.84,-6.09,43.13,52],
 ["bay-exit",-246.,-4.82,39.14,-214.,-5.82,49.46,58],
 ["2a-front",-347.21,-4.32,-1.92,-365.98,-1.62,3.8,66],
 ["2a-left",-351.72,-8.19,21.07,-365.93,-3.68,5.25,69],
 ["2a-right",-359.29,-7.21,-14.53,-366.23,-3.85,3.92,76],
 ["2a-walk",-360.04,-10.39,15.24,-365.81,-7.9,5.12,66],
 ["2a-detail",-357.89,-1.66,-1.83,-365.67,-2.14,.65,51],
 ["2a-street",-351.24,-10.08,31.87,-364.33,-5.85,10.03,68],
 ["2a-roof",-369.18,26.8,1.68,-371.86,7.3,4.24,62],
 ["2a-attic",-355.27,8.18,-.56,-367.15,8.51,2.38,52],
 ["2a-corner",-350.82,-5.29,11.44,-364.33,-1.19,10.95,76],
 ["2a-base",-358.88,-9.6,.01,-365.89,-9.44,2.12,49],
 ["13-flue",-386.31,13.07,29.4,-379.89,8.35,23.74,58],
 ["2a-stacks",-382.29,11.92,9.34,-374.87,9.82,10.85,52],
 ["2a-court",-384.11,-9.61,6.06,-377.89,-4.18,4.76,88],
 ["2a-north",-382.08,14.61,-12.52,-374.25,9.52,-1.34,52],
 ["2a-slope",-375.82,24.08,21.64,-373.93,8.52,10.16,68],
 ["2a-pitch",-360.08,14.4,19.93,-368.99,9.12,5.83,55],
 ["16-front",-369.49,-8.19,24.51,-364.17,-6.46,40.5,50],
 ["16-left",-345.47,-10.03,19.58,-357.03,-7.1,38.39,43],
 ["16-right",-382.55,-10.64,36.73,-362.31,-7.55,40.41,52],
 ["16-walk",-373.1,-10.45,39.13,-362.65,-9.6,39.92,62],
 ["16-detail",-356.14,-6.44,30.23,-359.18,-5.64,38.92,51],
 ["16-door",-364.81,-10.36,35.22,-363.37,-10.28,40.02,48],
 ["16-side",-340.23,-9.71,40.53,-355.33,-6.53,45.01,54],
 ["16-street",-348.56,-10.24,26.24,-362.45,-8.61,39.63,64],
 ["16-roof",-363.73,20.,42.61,-362.92,-1.47,46.7,58],
 ["16-ridge",-373.64,5.9,28.96,-364.81,1.52,46.24,36],
 ["16-return",-349.97,-9.99,54.1,-354.87,-7.53,42.15,59],
 ["16-opposite",-367.58,-9.43,29.61,-364.17,-6.56,40.5,72],
 ["16-across",-349.22,-9.71,37.78,-355.33,-6.53,45.01,77],
 ["16-join",-346.44,-9.41,49.12,-354.88,-6.27,52.74,74],
 ["16-party",-354.12,15.54,51.13,-359.41,-5.24,52.74,64],
 ["16-court",-377.42,3.54,44.38,-363.27,-5.24,49.52,61],
 ["16-loggia",-360.34,-5.38,34.69,-359.82,-6.95,39.38,61],
 ["fork-south",-1585.5,-14.5,-159.9,-1604.1,-15.86,-171.3,55],
 ["fork-drive",-1603.2,-14.8,-187.8,-1608.2,-16.3,-230.,50],
 ["fork-stop",-1609.48,-14.94,-237.66,-1611.,-16.5,-251.,55],
 ["fork-turn",-1609.74,-14.95,-246.,-1620.6,-16.3,-257.,57],
 ["fork-plan",-1622.,51.,-206.,-1622.,-16.,-210.,79],
 ["fork-north",-1623.,13.,-253.,-1623.,-16.,-254.,65],
 ["fork-merge",-1660.,-14.54,-252.45,-1728.,-15.73,-244.,57],
 ["fork-island",-1610.,10.,-178.,-1610.,-16.,-179.,54],
 ["fork-noentry",-1755.51,-14.53,-231.14,-1766.95,-13.7,-236.43,35],
 ["fork-sign",-1606.5,-14.5,-238.8,-1604.52,-13.94,-243.66,35],
 ["fork-refuge",-1600.4,-14.61,-242.3,-1601.12,-15.71,-256.,52],
 ["fork-gore",-1773.,31.,-236.,-1773.,-16.,-239.,61],
 ["fork-return",-1797.,-14.2,-241.3,-1757.,-16.,-230.,51],
 ["15-front",-383.41,-9.41,49.94,-389.36,-8.25,33.66,47],
 ["15-left",-402.38,-10.97,49.11,-391.66,-9.19,34.4,48],
 ["15-right",-371.9,-9.66,40.18,-388.16,-8.54,33.2,51],
 ["15-walk",-403.45,-11.01,40.87,-393.61,-10.19,35.86,64],
 ["15-detail",-395.04,-10.53,39.65,-396.57,-10.34,36.16,59],
 ["15-gable",-405.2,-9.83,33.17,-400.71,-9.74,33.16,68],
 ["15-door",-381.56,-10.79,36.01,-383.13,-10.76,31.54,53],
 ["15-roof",-385.47,12.77,35.8,-391.,-6.,26.,56],
 ["15-stack",-381.26,-1.73,34.63,-384.55,-4.,26.54,38],
 ["15-street",-410.81,-11.06,50.4,-389.36,-8.78,33.66,56],
 ["15-entry",-400.07,-11.06,40.08,-402.78,-10.45,30.18,63],
 ["15-oblique",-396.71,-11.01,40.31,-392.7,-10.34,34.87,59],
 ["15-oblique2",-396.42,-11.01,40.21,-392.41,-10.34,34.77,59],
 ["15-context",-394.74,-9.65,50.12,-388.15,-7.11,33.75,61],
 ["13-cross",-344.51,-10.04,30.75,-365.8,-4.43,24.26,66],
 ["13-boundary",-389.14,-7.39,46.17,-379.4,-5.24,29.8,66],
 ["13-row",-388.13,11.67,56.31,-378.,-.65,26.23,63],
 ["13-block",-355.4,32.14,24.,-362.,-.61,29.9,83],
 ["13-join",-353.33,-9.41,12.12,-364.39,-5.,10.89,67],
 ["13-front",-361.,-.12,48.,-370.34,-.03,26.4,64],
 ["13-left",-386.,-5.,45.1,-370.,-.65,26.23,66],
 ["13-right",-340.8,-4.1,26.,-363.,.68,21.3,69],
 ["13-walk",-354.,-10.61,35.,-366.,-3.57,24.4,83],
 ["13-detail",-356.,1.97,27.3,-362.,.54,22.9,46],
 ["13-base",-357.81,-10.26,30.88,-362.25,-9.6,22.43,54],
 ["13-side",-345.,.44,11.21,-363.,-.35,17.84,79],
 ["13-balcony",-371.,-2.09,35.78,-373.01,-3.59,27.45,66],
 ["13-street",-384.,-10.76,35.,-368.,-6.,27.,64],
 ["13-roof",-363.7,30.,29.,-371.,10.5,20.2,68],
 ["13-attic",-359.,12.44,33.2,-363.,11.45,23.54,42],
 ["13-eaves",-371.,10.91,35.44,-373.,9.,26.84,53],
 ["13-corner",-350.,-9.76,41.25,-364.22,-.12,23.57,65],
 ["14-front",-341.,-1.,12.,-336.52,-2.36,32.13,61],
 ["14-left",-322.,-5.,17.,-338.,-2.,32.,57],
 ["14-right",-361.,-4.1,22.1,-345.4,-2.3,36.73,63],
 ["14-walk",-354.,-10.23,26.,-346.,-3.57,36.4,79],
 ["14-detail",-353.,5.97,29.3,-346.,6.54,35.9,45],
 ["14-door",-349.35,-10.03,54.64,-343.1,-9.43,53.01,54],
 ["14-side",-365.,-2.04,55.21,-343.31,-2.35,51.84,59],
 ["14-balcony",-354.,-2.09,44.78,-344.29,-3.59,51.01,57],
 ["14-street",-363.,-10.02,27.75,-342.,-5.,34.,62],
 ["14-roof",-346.7,39.,34.,-336.,-.5,48.2,66],
 ["14-turn",-352.7,-9.64,31.25,-342.5,-8.7,51.96,64],
 ["14-back",-324.96,-6.59,54.1,-332.91,-7.42,49.17,75],
 ["14-base",-344.52,-9.41,66.84,-340.42,-9.99,63.26,64],
 ["14-plate",-349.82,-9.07,38.85,-346.72,-9.08,37.83,39],
 ["112-front",-323.76,-9.41,34.46,-322.89,-9.32,39.58,58],
 ["112-left",-322.06,-9.43,36.73,-323.24,-9.22,39.54,76],
 ["112-right",-324.94,-9.39,35.6,-322.80,-9.33,39.51,67],
 ["112-walk",-324.03,-9.27,29.52,-322.88,-9.44,39.24,51],
 ["112-roof",-322.,1.4,39.73,-322.39,-9.05,41.45,51],
 ["112-flash",-323.85,-7.71,37.13,-323.63,-7.97,39.46,33],
 ["112-street",-329.62,-9.73,21.56,-325.32,-9.91,28.04,64],
 ["112-screen",-325.7,-9.55,24.38,-325.59,-9.93,28.11,79],
 ["112-context",-326.,12.,16.12,-322.,-8.,36.91,55],
 ["DF14-shelter", -891.21, -12.47, 82.04, -891.23, -12.765, 89.095, 46],
 ["DF14-bench", -893.9, -12.46, 86.23, -890.8, -12.94, 89.41, 59],
 ["DF14-back", -886.6, -12.47, 90.68, -892.0, -12.72, 89.66, 64],
 ["DF10-shelter", -1013.86, -12.64, 64.12, -1013.0, -13.0, 57.5, 49],
 ["DF10-angle", -1008.97, -12.66, 60.68, -1013.14, -13.0, 57.54, 57],
 ["DF10-bench", -1014.58, -12.75, 60.09, -1012.81, -13.17, 57.0, 62],
 ["DF10-drive", -1025.0, -12.71, 63.38, -1013.04, -13.01, 57.5, 44],
 ["DF10-back", -1019.0, -12.74, 53.35, -1012.4, -13.0, 57.56, 55],
 ["DF10-plan", -1013.0, 8.0, 63.0, -1012.0, -14.0, 60.0, 62],
 ["DF10-walk", -1002.0, -12.54, 58.0, -1013.0, -12.97, 56.0, 55],
 ["E0CF-base", -298.72,-8.728,31.28,-304.2,-9.61,24,61],
 ["E0CF-stone-west", -317.8,-9.41,23.21,-314.9,-10.51,24.31,50],
 ["E0CF-stone", -306.2,-8.826,20.36,-315,-9.97,24.51,64],
 ["E0CF-east", -284, -7.739, 22.64, -308, -6.359, 22, 65],
 ["D6AD-west", -324.63, -9.288, 22.984, -298, -6.782, 18, 63],
 ["E0CF-pass", -301.78, -8.613, 17.29, -315, -6.872, 22, 72],
 ["E0D3-drive", -301.556, -8.61, 21.98, -289.67, -6.81, 37.94, 68],
 ["E0CF-return", -323.93, -9.262, 24.42, -302.94, -6.72, 22.81, 63],
 ["E0CF-plan", -308, 32, 28, -306, -8, 24, 66],
 ["E0CF-yard", -301, -8.42, 41.59, -314, -6.4, 36, 68],
 ["E0CF-front", -317, -8.768, 4, -314, -5.7, 24, 58],
 ["E0CF-left", -294, -8.38, 14, -310, -5.0, 26, 57],
 ["E0CF-right", -330, -9.0, 17, -316, -5.9, 24, 61],
 ["E0CF-walk", -306, -8.59, 19.5, -315, -6.84, 24, 67],
 ["E0CF-detail", -307, -8.55, 18, -305, -4.58, 23, 51],
 ["E0CF-street", -285, -7.95, 19, -311, -5.68, 25, 48],
 ["E0CF-roof", -310, 13, 16, -312, -0.9, 28, 61],
 ["E0CF-side", -289, -7.98, 29, -303, -4.19, 29, 60],
 ["E0D3-sign",-273.73,-7.26,36.16,-273.85,-6.76,38.13,52],
 ["E0D3-canopy",-278.59,-7.31,36.4,-279.23,-6.684,42.15,61],
 ["D6AD-arms",-305.6,-2.79,16.9,-305.79,-2.71,12.734,49.],
 ["D7D7-front",-291,-7.26,36,-286,-2.4,15,57],
 ["D7D7-left",-301,-8.32,22,-286,-3.3,15,63],
 ["D7D7-right",-270,-6.43,29,-286,-3.1,15,64],
 ["D7D7-walk",-293,-7.96,21,-285,-5.27,15,62],
 ["D7D7-detail",-287,-7.8,20.2,-286,-7.49,15.48,51],
 ["D7D7-street",-307,-8.98,20,-282,-4.53,16,63],
 ["D7D7-roof",-291,17,29,-284,3,9,65],
 ["D6AD-front", -309, -8.6, 32, -310, -5, 13, 57],
 ["D6AD-left", -326, -9.6, 22, -310, -6, 13, 60],
 ["D6AD-right", -294, -8, 21, -310, -6, 13, 60],
 ["D6AD-walk", -303, -8.94, 19, -311, -7, 13, 67],
 ["D6AD-detail", -309, -9, 17, -310, -8.48, 12.6, 52],
 ["D6AD-street", -335, -9.7, 23, -311, -7.2, 12.7, 57],
 ["D6AD-roof", -314, 11, 30, -310, -1, 7, 58],
 ["E0D3-front", -286, -7.6, 20, -282, -4.2, 44, 55],
 ["E0D3-left", -266, -6.8, 29, -282, -5, 44, 60],
 ["E0D3-right", -301, -8.2, 22, -282, -5, 44, 59],
 ["E0D3-walk", -279, -7.6, 32, -280, -6.45, 44, 58],
 ["E0D3-detail", -283, -7.54, 36, -282, -7.6, 43.6, 48],
 ["E0D3-street", -310, -9.1, 19, -282, -6, 43, 59],
 ["E0D3-roof", -289, 15, 22, -282, -2, 49, 59],
 ["hut-front",-1827.85,-14.13,-247.18,-1828.62,-13.93,-241.13,44],
 ["hut-left",-1824.21,-14.15,-245.31,-1828.75,-14.,-239.8,47],
 ["hut-right",-1833.04,-14.13,-245.45,-1828.75,-14.,-239.8,44],
 ["hut-detail",-1827.77,-14.15,-243.31,-1828.62,-14.37,-241.13,48],
 ["hut-walk",-1835.9,-14.07,-247.24,-1828.75,-14.,-240.9,54],
 ["hut-roof",-1831.3,-9.6,-243.3,-1828.75,-13.3,-239.73,49],
 ["hut-track",-1830.94,-14.05,-260.52,-1833.1,-13.69,-239.2,45],
 ["hut-street",-1839.3,-14.08,-253.45,-1831.82,-13.67,-250.67,63],
 ["0EE4-cycle",-1858,-4.8,-283,-1856,-15.55,-273,55],
 ["0EE4-east", -1822, -14.2, -254, -1857, -13.6, -260, 60],
 ["0EE4-north", -1852, -14.1, -288, -1856, -14, -253, 61],
 ["0EE4-west", -1882, -14.3, -258, -1838, -13.7, -255, 59],
 ["0EE4-plan", -1858, 58, -247, -1858, -16, -265, 62],
 ["E01C-cross",-796.25,-12.45,87.66,-802.,-13.,82.88,57],
 ["E01C-cars",-807.5,-11.7,78.32,-801.6,-13.,83.,64],
 ["E01C-plan",-801.5,10.,85.3,-802.,-13.9,83.1,56],
 ["DF14-stop",-890,-12.38,86.,-895.53,-12.83,87.6,58],
 ["DF14-drive",-873,-11.97,76.,-888.,-13.,81.,52],
 ["DF14-walk",-901.,-12.33,86.2,-883.,-12.38,85.6,53],
 ["DF14-east", -866, -12.1, 81, -901, -11, 80, 61],
 ["DF14-west", -905, -11.9, 84, -862, -11, 81, 61],
 ["DF14-plan", -880, 41, 98, -880, -14, 81, 56]
]
const SCOPES={

 "baylas":[["D7D3","D7D4"],[-216,20],["park-snow","las-front","las-left","las-right","las-entry","las-walk","las-sign","las-door2","las-upper","las-roof","las-back","las-seam","las-context","las-yard","las-step","las-jamb","las-canopy","las-masonry","las-seam2","las-ridge","las-rear-step","park-over","park-plan","park-left","park-right","park-walk","park-foot","park-front","park-drive","park-mark","park-poles","park-context","park-se","park-plates","park-near","park-kerb","park-gap","park-road","park-wheels"]],
 "baysow":[["D7D4"],[-220,34],["sow-winter","sow-snow","sow-front","sow-left","sow-right","sow-walk","sow-base","sow-pair","sow-frieze","sow-corner","sow-balcony","sow-crest","sow-side","sow-door","sow-yarddoor","sow-run","sow-cross","sow-roof","sow-back","sow-west","sow-context","sow-steps","sow-rake","sow-plate","sow-stacks","sow-eaves"]],
 "baytower":[["E4BE","E4BF","E0D4"],[-187,76],["tower-winter","tower-front","tower-left","tower-right","tower-walk","tower-east","tower-street","tower-short","tower-bow","tower-balcony","tower-door","tower-shop","tower-rib","tower-dome","tower-crown","tower-roof","tower-ridge","tower-seam","tower-seamtop","tower-yard","tower-join","tower-context","tower-arch","tower-lower","tower-saj","tower-hall","tower-jamb","tower-toe","tower-pharmacy","tower-return","tower-sill","tower-10joint","tower-12joint"]],
 "bay4":[["E4BF"],[-197,62],["four-front","four-left","four-right","four-walk","four-door","four-number","four-bay","four-sign","four-roof","four-context","four-upper","four-shop","four-return","four-attic","four-base","four-brick","four-eastsign","four-rear","four-elbow","four-sill","four-westwalk","four-skylight","four-advert","four-atticside"]],
 "bay468":[["E4BF","E0D4","D760"],[-215,54],["strip-overview","strip-sidewalk","strip-return","strip-join","strip-pipe","strip-ridge","strip-air","strip-behind","pair-east","pair-west","pair-join","pair-low"]],
 "bay68":[["E0D4","D760"],[-222,51],["pair-road","pair-east","pair-west","pair-base","pair-join","pair-yard","pair-peak","pair-air","pair-loop","pair-pipe","pair-low"]],
 "bay6":[["E0D4"],[-213,54],["six-front","six-left","six-right","six-walk","six-door","six-bracket","six-gate","six-detail","six-roof","six-context","six-upper","six-shop","six-return","six-mat","six-iron","six-fan","six-stack"]],
 "bay8":[["D760"],[-235,46],["eight-front","eight-left","eight-right","eight-walk","eight-door","eight-sign","eight-window","eight-approach","eight-roof","eight-context","eight-bracket","eight-rear","eight-stack","eight-pipes"]],
 "bay25":[["survey25"],[-226,45],["bay-front","bay-left","bay-right","bay-foot","bay-edge","bay-plan","bay-exit","bay-east","bay-corner","bay-west","bay-north"]],
 "mos2a":[["E013"],[-366,9],["2a-front","2a-left","2a-right","2a-walk","2a-detail","2a-street","2a-roof","2a-attic","2a-base","2a-pitch"]],
 "mosstar":[["E013","E012","DB29","DF80","D7F4","E011"],[-366,9],["2a-front","2a-left","2a-walk","2a-street","2a-corner","2a-pitch","2a-stacks","2a-court","2a-north","2a-slope","13-flue","13-corner","13-street"]],
 "mos16":[["DF80"],[-363,41],["16-front","16-left","16-right","16-walk","16-detail","16-door","16-side","16-street","16-roof","16-ridge","16-return","16-loggia"]],
 "moscorner":[["DF80","D7F4","E012","E013","DB29","DF7E"],[-363,41],["16-opposite","16-left","16-right","16-walk","16-across","16-street","16-return","13-cross","13-block","16-join","16-court","16-party"]],
 "mos15":[["DB29"],[-389,34],["15-front","15-left","15-right","15-walk","15-detail","15-gable","15-door","15-roof","15-stack","15-street","15-oblique","15-oblique2"]],
 "mosrow":[["DB29","E012","E00F"],[-389,34],["15-front","15-left","15-walk","15-door","15-entry","15-context","13-boundary","13-row","13-attic"]],
 "mosbend":[["E012","E013","DB29","DF80","D7F4"],[-366,24],["13-cross","13-boundary","13-row","13-block","13-join","13-corner","13-street"]],
 "mos13":[["E012"],[-366,24],["13-front","13-left","13-right","13-walk","13-detail","13-base","13-side","13-balcony","13-street","13-roof","13-flue","13-attic","13-eaves","13-corner"]],
 "mos14":[["D7F4"],[-345,40],["14-front","14-left","14-right","14-walk","14-detail","14-door","14-side","14-balcony","14-street","14-roof","14-turn","14-plate","14-base","14-back"]],
 "mos112":[["osm-221183006","E0CF","D7F4","E0D1"],[-324,33],["112-front","112-left","112-right","112-walk","112-roof","112-flash","112-street","112-screen","112-context"]],
 "mosblock":[["D6AD","D7D7","D7D6","E0D3"],[-286,24],["D6AD-front","D6AD-right","D7D7-front","D7D7-street","E0D3-front","E0D3-street","D7D7-roof"]],
 "mos7":[["D7D7"],[-286,15],["D7D7-front","D7D7-left","D7D7-right","D7D7-walk","D7D7-detail","D7D7-street","D7D7-roof"]],
 "mos9":[["D6AD"], [-310, 13], ["D6AD-front", "D6AD-left", "D6AD-right", "D6AD-walk", "D6AD-detail", "D6AD-street", "D6AD-roof","D6AD-arms"]],
 "mosgroup":[["E0CF", "D6AD", "D7D7", "E0D3"], [-305, 24], ["E0CF-east", "D6AD-west", "E0CF-pass", "E0D3-drive", "E0CF-return", "E0CF-plan", "E0CF-yard"]],
 "mos12":[["E0CF"], [-314, 24], ["E0CF-front", "E0CF-left", "E0CF-right", "E0CF-walk", "E0CF-detail", "E0CF-street", "E0CF-roof", "E0CF-side", "E0CF-base", "E0CF-stone", "E0CF-stone-west"]],
 "mos10":[["E0D3"], [-282, 44], ["E0D3-front", "E0D3-left", "E0D3-right", "E0D3-walk", "E0D3-detail", "E0D3-street", "E0D3-roof","E0D3-sign","E0D3-canopy"]],
 "mosrail":[["osm-906074649"],[-1829,-240],["hut-front","hut-left","hut-right","hut-detail","hut-walk","hut-roof","hut-track","hut-street"]],
 "mosfork":[["E082","E18D","E18B","E189"],[-1690,-215],["fork-south","fork-drive","fork-stop","fork-turn","fork-plan","fork-north","fork-merge","fork-gore","fork-return","fork-sign","fork-refuge","fork-island","fork-noentry"]],
 "moswest":[["osm-906074649","0EE4", "0EE5", "D4CC", "0469", "E846"], [-1858, -260], ["0EE4-east", "0EE4-north", "0EE4-west", "0EE4-plan","0EE4-cycle"]],
 "moscross":[["E01C","DF42","DE7A"],[-803,83],["E01C-cross","E01C-cars","E01C-plan"]],
 "mosreverse":[["E01C","DF42","DE7A"],[-803,83],["E01C-cross","E01C-cars","E01C-plan"]],
 "moslife":[["DF14","E8A5","DB06","DB05"],[-881,81],["DF14-stop","DF14-drive","DF14-walk","DF14-plan","DF14-shelter","DF14-bench","DF14-back"]],
 "mos03":[["DF10"], [-1013, 58], ["DF10-shelter", "DF10-angle", "DF10-bench", "DF10-drive", "DF10-back", "DF10-plan", "DF10-walk"]],
 "mosjoin":[["DF14", "E8A5", "DB06", "DB05"], [-881, 81], ["DF14-east", "DF14-west", "DF14-plan"]],

 "court":[["E7C8"],[330,-181],["E7C8-lane","E7C8-north","E7C8-stairs","E7C8-wall","E7C8-portal","E7C8-risers","E7C8-landing","E7C8-corner","E7C8-benches","E7C8-court"]],

 "waska":[["DB72","D7A6","DB73","DB74"],[336,-198],["Waska-west","Waska-east","Waska-bima","DB72-gallery","D7A6-gallery","DB73-gallery","DB74-gallery","Waska-walk","Waska-roof"]],
 "waska8":[["DB72"],[317,-212],["DB72-gallery","DB72-yard"]],
 "waska10":[["D7A6"],[332,-206],["D7A6-gallery","D7A6-yard"]],
 "waska12":[["DB73"],[343,-202],["DB73-gallery","DB73-yard"]],
 "waska14":[["DB74"],[356,-195],["DB74-gallery","DB74-yard"]],
 "weks17":[["DC35"],[387,-97],["DC35-street","DC35-sign","DC35-roof"]],
 "weksjoin":[["DC35","DC36"],[384,-102],["DC36-corner","DC36-side","DC36-awning","DC36-lamp","DC35-street","DC35-sign","DC35-roof","DC35-join"]],
 "weks19":[["DC36"],[385,-108],["DC36-corner","DC36-side","DC36-awning","DC36-lamp"]],
 "stylframe":[["DCF6"],[367,-138],["DCF6-street","DCF6-upper"]],
 "florenceroof":[["DD16","E091","E092"],[369,-151],["DD16-street","DD16-roof","DD16-join","DD16-portal","DD16-sign"]],
 "florencejoin":[["DD16","E091","E092"],[369,-151],["DD16-sign","DD16-portal","DD16-street","DD16-roof","DD16-north","E091-front","E091-grille","E091-arch","E091-return","E091-roof","DD16-join"]],
 "gable12":[["E08F"],[335,-158],["E08F-bima","E08F-stair","E08F-grille","E08F-north","E08F-roof","E08F-front","E08F-entry","E08F-lane","E08F-gallery","E08F-view","E08F-eaves","E08F-back"]],
 "lanepair":[["E08F","E090"],[349,-163],["E090-wing","E090-gable","E090-alley","E090-join","E090-path","E08F-side","E090-plaque","E090-west","E08F-gallery"]],
 "innroof":[["E090"],[353,-161],["E090-join","E090-gable","E090-wing"]],
 "hotel":[["E6DF"],[391,-87],["E6DF-west","E6DF-entry","E6DF-south","E6DF-link","E6DF-planters","E6DF-lettering","E6DF-sign","E6DF-step","E6DF-shop","E6DF-dormer","E6DF-gable","E6DF-east","E6DF-roof","E6DF-full","E6DF-facade","E6DF-portal","E6DF-annex","E6DF-windows","E6DF-return"]],
 "gate17":[["DCF7"],[352,-135],["DCF7-east","DCF7-gate","DCF7-centre","DCF7-shop","DCF7-west","DCF7-north","DCF7-crest","DCF7-roof","DCF7-arch","DCF7-wing","DCF7-rear","DCF7-oblique","DCF7-yard","DCF7-yardroof"]],
 "heritage":[["E08D"],[311,-158],["E08D-heritage","E08D-side","E08D-wall","E08D-sign","E08D-front","E08D-entry","E08D-shutters","E08D-street","E08D-roof","E08D-plaque","E08D-terrace","E08D-north","E08D-centre","E08D-steps","E08D-plinth","E08D-landing","E08D-overhead"]],
 "inn":[["E090"],[360,-151],["E090-doors","E090-hinges","E090-plaque","E090-front","E090-roof","E090-west"]],
 "florence":[["DD16","E091"],[369,-151],["DD16-sign","DD16-portal","DD16-street","DD16-roof","DD16-north","E091-front","E091-grille","E091-arch","E091-return","E091-roof"]],
 "styl":[["DCF6"],[367,-138],["DCF6-shop","DCF6-entry","DCF6-street","DCF6-upper","DCF6-north"]],
 "styljoin":[["DCF6","DCF3"],[367,-138],["DCF6-shop","DCF6-entry","DCF6-street","DCF6-upper","DCF6-north","DCF6-drain","DCF6-walk"]],
 "kreta10":[["DCF3"],[365,-120],["DCF3-east","DCF3-door","DCF3-corner","DCF3-red","DCF3-south","DCF3-upper","DCF3-steps"]],
 "garden":[["E092","BP4"],[384,-136],["E092-gable","E092-street","E092-entry","E092-side","E092-plan","E092-garden","E092-leaf","E092-bench","E092-gate","BP4-west","E092-summer"]],
 "z22":[["E092"],[381,-135],["E092-upper","E092-portal","E092-plaster","E092-entry","E092-gate"]],
 "bp4west":[["BP4"],[399,-134],["BP4-west","BP4-roof","BP4-door","BP4-walk","BP4-lamps"]],
 "bp4join":[["E092","E093","BP4"],[396,-143],["BP4-arch","BP4-plan","BP4-yard","BP4-bend","BP4-corner"]],
 "bp4":[["BP4"],[399,-134],["BP4-corner","BP4-front","BP4-plan","BP4-clock","BP4-east","BP4-door"]],
 "dac2gate":[["DAC2"],[298,-247],["DAC2-gate","DAC2-corner"]],
 "dac2roof":[["DAC2"],[298,-247],["DAC2-walowa","DAC2-corner","DAC2-dormer"]],
 "dac2front":[["DAC2"],[298,-247],["DAC2-walowa","DAC2-gate","DAC2-corner"]],
 "dac2":[["DAC2"],[298,-247],["DAC2-walowa","DAC2-gate","DAC2-corner","DAC2-rail","DAC2-dormer"]],
 "dbabsign":[["DBAB"],[270,-228],["DBAB-sign","DBAB-cassette"]],
 "dbab":[["DBAB"],[270,-228],["DBAB-front", "DBAB-left", "DBAB-walowa", "DBAB-return", "DBAB-oriel"]],
 "roof47":[["E093"],[394,-165],["E093-square","E093-right","E093-eaves","E093-front"]],
 "shop47":[["E093"],[399,-164],["E093-front", "E093-right", "E093-detail"]],
 "lwshop":[["twL02"],[434,-140],["twL02-front","twL02-shop"]],
 "lwfront":[["twL02"],[434,-140],["twL02-front", "twL02-left", "twL02-detail"]],
 "db74":[["DB74"],[361,-201],["DB74-front","DB74-door","DB74-east","DB74-forteczna","DB74-west-lower","DB74-west-upper"]],
 "dd15":[["DD15"],[378,-209],["DD15-end","DD15-chamfer"]],
 "e093":[["E093"],[392,-170],["E093-square"]],
 "twL02":[["twL02"],[420,-163],["twL02-hip","twL02-pitch","twL02-junction-east","twL02-walowa"]],
 "corner":[["E093","twL02"],[407,-163],["E093-square","twL02-hip","twL02-pitch","twL02-junction-east","twL02-walowa","walowa-turn","walowa-exit"]],
 "walowa":[["DB74","DD15"],[372,-202],["DB74-front","DB74-door","DB74-east","DB74-forteczna","DB74-west-lower","DB74-west-upper","DD15-end","DD15-chamfer"]],
 "square":[["DB74","DD15","E090","E091","E093","twL02"],[383,-183],["E093-square","square-west","square-east","square-wall","square-overview"]],
 "street":[["DB74","DD15","E090","E091","E093","twL02"],[383,-183],["E093-square","square-west","square-east","square-wall","square-overview","DB74-front","DB74-door","DB74-east","DB74-forteczna","DB74-west-lower","DB74-west-upper","DD15-end","DD15-chamfer","twL02-hip","twL02-pitch","twL02-junction-east","twL02-walowa","walowa-turn","walowa-exit"]]
}
var scene
var surface
var views=[]
var parked_row
var group_name
var folder
var deadline

func _ready():
 if OS.get_environment("TW660_ISOLATED")!="1" or not "--spot660" in OS.get_cmdline_user_args():
  get_tree().quit(2)
  return
 deadline=get_tree().create_timer(45.)
 deadline.timeout.connect(func():get_tree().quit(2))
 call_deferred("start")

func start():
 group_name=""
 for arg in OS.get_cmdline_user_args():
  if arg.begins_with("--area="):group_name=arg.trim_prefix("--area=")
 if not SCOPES.has(group_name):
  get_tree().quit(2)
  return
 var lines=FileAccess.get_file_as_string("res://v660/views.gd").split("\n")
 var targets=SCOPES[group_name][0]
 var ids=SCOPES[group_name][2]
 for id in ids:
  if group_name in ["baytower","baylas","baysow","bay25","bay8","bay6","bay68","bay4","bay468"] or group_name.begins_with("mos"):
   for pose in MOS_VIEWS:
    if pose[0]==id:views.append(pose)
   continue
  if id=="E092-summer":
   views.append([id,378.908,5.057,-130.336,381.902,6.12,-124.03,76.])
   continue
  if id=="BP4-arch":
   views.append([id,386.45,4.914,-118.763,391.429,5.476,-124.47,66.])
   continue
  if id=="BP4-yard":
   views.append([id,415.36,4.34,-144.053,400.98,7.667,-153.18,65.])
   continue
  if id=="BP4-bend":
   views.append([id,390.495,5.244,-119.398,383.0,6.853,-129.712,73.])
   continue
  if id=="BP4-clock":
   views.append([id,400.5,5.75,-119.738,403.58,8.665,-127.287,65.])
   continue
  if id=="BP4-east":
   views.append([id,416.663,5.18,-144.564,409.8,9.24,-134.603,78.])
   continue
  if group_name.begins_with("dac2"):
   for pose in GOLD:
    if pose[0]==id:views.append(pose)
   continue
  if group_name.begins_with("dbab"):
   for pose in RYBNA29:
    if pose[0]==id:views.append(pose)
   continue
  if group_name=="roof47" and id=="E093-eaves":
   views.append(["E093-eaves",411.4,10.43,-177.15,398.4,13.42,-168.15,52.])
   continue
  if group_name in ["shop47","roof47"] and id!="E093-square":
   for pose in SHOP47:
    if pose[0]==id:views.append(pose)
   continue
  if group_name in ["lwfront","lwshop"]:
   for pose in LW_FRONT:
    if pose[0]==id:views.append(pose)
   continue
  for line in lines:
   if not line.strip_edges().begins_with("[\""+id+"\","):continue
   var row=JSON.parse_string(line.strip_edges().trim_suffix(",").trim_suffix("]:"))
   if row is Array and row.size()==8:views.append(row)
 if views.size()!=ids.size():
  push_error("Missing or repeated local camera")
  get_tree().quit(2)
  return
 print("TW_SPOT begin ",group_name," ",Time.get_ticks_msec())
 surface=SubViewport.new()
 surface.size=Vector2i(1280,720)
 surface.own_world_3d=true
 surface.render_target_update_mode=SubViewport.UPDATE_DISABLED
 add_child(surface)
 scene=preload("res://v660/district.gd").new()
 surface.add_child(scene)
 scene.set_process(false)
 terrain_and_finishes(scene)
 var measure_entries=group_name in ["hotel","gate17","heritage","gable12","inn","innroof","lanepair"] or "DD16" in targets or "DCF6" in targets or "DC35" in targets or "DC36" in targets
 if measure_entries:scene.measuring=true
 var built=[]
 if group_name in ["baytower","baylas","baysow","bay25","bay8","bay6","bay68","bay4","bay468"] and await bay_sources():
  if group_name=="bay25":built.append("survey25")
  elif group_name in ["baytower","bay6","bay68","bay4","bay468"]:
   if await shops_source(group_name in ["bay68","bay468"]):built.append_array(targets)
  elif group_name in ["baylas","baysow"]:
   if await eight_sources(true):built.append_array(targets)
  elif await eight_sources():built.append("D760")
 if group_name.begins_with("mos"):
  preload("res://v660/moscickiego/street.gd").furniture(scene,group_name)
  var rows=JSON.parse_string(FileAccess.get_file_as_string("res://v660/infill.json"))
  if "DF7E" in targets:rows.append_array(JSON.parse_string(FileAccess.get_file_as_string("res://v660/repairs.json")))
  var selected=rows.filter(func(pair):return pair[0][0] in targets)
  if selected:
   await preload("res://v660/infill.gd").build_rows(scene,selected)
   for pair in selected:built.append(pair[0][0])
  if "osm-906074649" in targets:built.append("osm-906074649")
  if group_name!="mosrail":built.append_array(await preload("res://v660/moscickiego/survey.gd").build(scene,targets))
 for row in JSON.parse_string(FileAccess.get_file_as_string("res://v660/blocks.json")):
  var bend=group_name=="gate17" and row[0]=="DCF3"
  if bend or (group_name.begins_with("waska") and "DB72" in targets and row[0]=="DC5F"):
   # Only the collision faces along the walk, never the entire neighbour.
   var body=StaticBody3D.new()
   body.name="Lot_"+row[0]
   var faces=PackedVector3Array()
   for i in ([7] if bend else [4,5]):
    var a=Vector3(row[1][i-1][0],1.,row[1][i-1][1])
    var b=Vector3(row[1][i][0],1.,row[1][i][1])
    var h=Vector3.UP*(row[2]+row[8][i]-1.)
    faces.append_array(PackedVector3Array([a,b,b+h,a,b+h,a+h]))
   var corner_shape=CollisionShape3D.new()
   corner_shape.shape=ConcavePolygonShape3D.new()
   corner_shape.shape.backface_collision=true
   corner_shape.shape.set_faces(faces)
   body.add_child(corner_shape)
   scene.add_child(body)
  if row[0] not in targets:continue
  if row[0]=="E7C8":preload("res://v660/bima.gd").new().build(scene)
  else:scene.block(row)
  built.append(row[0])
 if "D6AD" in targets:preload("res://v660/moscickiego/fronts.gd").new().install(scene,"D6AD")
 if "E092" in targets and not original22():
  push_error("Incomplete E092 surface or overlap with DD16")
  get_tree().quit(2)
  return
 if group_name in ["roof47","bp4join"]:
  if not survey_fragment(true) or not scene.has_node("E093_Gutters") or not scene.has_node("E093_South"):
   push_error("Missing preserved E093 roof or gutters")
   get_tree().quit(2)
   return
 if "DAC2" in targets:
  for pair in JSON.parse_string(FileAccess.get_file_as_string("res://v660/infill.json")):
   if pair[0][0]!="DAC2":continue
   if not survey_fragment():
    push_error("No original street wall")
    get_tree().quit(2)
    return
   await preload("res://v660/infill.gd").build_rows(scene,[pair])
   built.append("DAC2")
 if "BP4" in targets:
  preload("res://v660/pilznenska4.gd").new().build(scene)
  built.append("BP4")
 var initial_doors=0
 if "twL02" in targets:
  for row in JSON.parse_string(FileAccess.get_file_as_string("res://v660/eastern.json")):
   if row[0]!="twL02":continue
   corner(scene,row)
   initial_doors=scene.entrance_points.get("twL02",[]).size()
   built.append(row[0])
 await scene.finish_joinery()
 if group_name=="hotel":
  if not slopes(["E6DF"]):
   push_error("No Zakatna 19 roof")
   get_tree().quit(2)
   return
  preload("res://v660/zakatna19.gd").new().install(scene)
 if group_name=="gate17":
  if not slopes(["DCF7"]):
   push_error("No Zydowska 17 roof")
   get_tree().quit(2)
   return
  preload("res://v660/zydowska17.gd").new().build(scene)
 if group_name=="heritage":
  if not slopes(["E08D"]):
   push_error("No Zydowska 8 roof")
   get_tree().quit(2)
   return
  preload("res://v660/zydowska8.gd").new().build(scene)
 if group_name in ["gable12","lanepair"]:
  if not slopes(["E08F"]):
   push_error("No Zydowska 12 roof")
   get_tree().quit(2)
   return
  preload("res://v660/zydowska12.gd").new().build(scene)
 if group_name in ["inn","innroof","lanepair"]:
  if not slopes(["E090"]):
   push_error("Missing roof at Zydowska 16")
   get_tree().quit(2)
   return
  preload("res://v660/zydowska16.gd").new().build(scene)
 if "DD16" in targets:
  if not slopes(["DD16","E091"]):
   push_error("Missing roof at PTTK")
   get_tree().quit(2)
   return
  preload("res://v660/florence.gd").new().build(scene)
 if "DC35" in targets:
  if not slopes(targets):
   push_error("Missing Wekslarska roof")
   get_tree().quit(2)
   return
  preload("res://v660/wekslarska17.gd").new().build(scene)
 if "DC36" in targets:preload("res://v660/wekslarska19.gd").new().build(scene)
 if "DCF6" in targets:preload("res://v660/zydowska19.gd").new().build(scene)
 if "DCF3" in targets:preload("res://v660/kreta10.gd").new().build(scene)
 if "E092" in targets:preload("res://v660/ogrod22.gd").new().build(scene,"DD16" in targets)
 if "DAC2" in targets:
  load("res://v660/gold.gd").new().local_offices(scene)
  if not scene.has_node("Goldhammera1_DAC2") or not scene.has_node("Lot_DAC2/Envelope") or scene.has_node("Walowa26_D64A"):
   push_error("Invalid isolated DAC2 envelope")
   get_tree().quit(2)
   return
 # Three front entrances plus a fourth door in the chamfer for DD15.
 var expected_doors={"DB74":3,"DD15":4}
 var initial={}
 for key in expected_doors:initial[key]=scene.entrance_points.get(key,[]).size()
 if group_name.begins_with("waska"):
  if not slopes(targets):
   push_error("No original roof above Waska")
   get_tree().quit(2)
   return
  preload("res://v660/waska.gd").new().build(scene,targets)
  expected_doors.erase("DB74")
 elif "DB74" in targets or "DD15" in targets:
  var east=preload("res://v660/walowa_east.gd").new()
  east.prepare_facade(scene)
  if "DD15" in targets:east.hungarian_square()
  if "DB74" in targets:
   var south=preload("res://v660/walowa_south.gd").new()
   south.prepare_facade(east)
   south.forteczna()
  for detail in east.merchandise.bake().values():
   if detail.get_surface_count():
    preload("res://v660/models.gd")._add(scene,"shell",detail,87.)
 if group_name in ["square","street"]:
  preload("res://v660/hungarian_square.gd").new().build(scene)
 if "E013" in targets:
  var windows=0
  for peak in scene.get_node("MOS_E013").get_meta("dormers"):
   var hits=0
   for batch in scene.batches.values():
    if not batch[0] in scene.panes:continue
    for pane in batch[1]:
     if pane.origin.distance_to(peak-Vector3.UP*.99)<.03:hits+=1
   if hits==1:windows+=1
  if windows!=4:
   push_error("Missing or repeated E013 roof windows")
   get_tree().quit(2)
   return
  print("TW_MOS attic2a ",windows)
 if "E012" in targets:
  var panes=0
  for peak in scene.get_node("MOS_E012").get_meta("dormers"):
   var hits=0
   for batch in scene.batches.values():
    if not batch[0] in scene.panes:continue
    for pane in batch[1]:
     if pane.origin.distance_to(peak-Vector3.UP*.99)>.03:continue
     if pane.basis.get_scale().distance_to(Vector3(1.312,1.041,.048))<.003:hits+=1
   if hits==1:panes+=1
  if panes!=5:
   push_error("Missing or repeated dormer glass "+str(panes))
   get_tree().quit(2)
   return
  print("TW_MOS dormer_glass ",panes)
 scene.flush()
 for key in targets:
  var lot=scene.get_node_or_null("Lot_"+key)
  if group_name=="baylas" and key=="D7D3":
   lot=scene.get_node_or_null("MOS_Entry_D7D3")
   if not scene.has_node("Lasuch_D7D3") or not scene.has_node("MOS_D7D3_Slopes"):lot=null
  if group_name in ["baytower","bay6","bay68","bay4","bay468"]:
   if key=="E4BE" and scene.has_node("Krakowska_13_E4BE") and scene.has_node("MOS_E4BE_Slopes") and built.count(key)==1:continue
   lot=scene.get_node_or_null("MOS_Entry_"+key)
   if not scene.has_node("MOS_"+key+"_Slopes"):lot=null
  if built.count(key)!=1 or not lot or not lot.get_child_count():
   push_error("Missing lot "+key)
   get_tree().quit(2)
   return
  if expected_doors.has(key) and scene.entrance_points.get(key,[]).size()-initial[key]!=expected_doors[key]:
   push_error("Invalid door count "+key+" "+str(scene.entrance_points.get(key,[]).size()-initial[key]))
   get_tree().quit(2)
   return
 if group_name.begins_with("dac2"):
  if not await check_dac2():
   push_error("DAC2 doorway collision mismatch")
   get_tree().quit(2)
   return
 if "DBAB" in targets:
  if not await check_rybna():
   push_error("DBAB door or slope mismatch")
   get_tree().quit(2)
   return
  for name in ["RybnaCurve","RybnaCartouche","WalowaDisplay","DBAB_Oriel"]:
   if not scene.has_node(name):
    push_error("Missing component "+name)
    get_tree().quit(2)
    return
 if "E093" in targets and (not scene.has_node("E093_Finish") or not scene.has_node("E093_Hedge")):
  push_error("Missing E093 finish or hedge")
  get_tree().quit(2)
  return
 if "twL02" in targets and (not scene.has_node("Lwowska_twL02") or initial_doors!=8):
  push_error("Missing Lwowska corner frontage")
  get_tree().quit(2)
  return
 if group_name in ["lwfront","lwshop"]:
  var valid=await check_lwfront()
  if not valid:
   push_error("Frontage approach or collision mismatch")
   get_tree().quit(2)
   return
 if group_name.begins_with("waska"):
  await get_tree().physics_frame
  await get_tree().physics_frame
  if not preload("res://v660/waska.gd").probes(scene.get_world_3d().direct_space_state,targets):
   push_error("Waska approach")
   get_tree().quit(2)
   return
 if "E7C8" in targets:
  await get_tree().physics_frame
  await get_tree().physics_frame
  if not preload("res://v660/bima_court.gd").probes(scene.get_world_3d().direct_space_state):
   push_error("Bima courtyard")
   get_tree().quit(2)
   return
 if measure_entries:
  await get_tree().physics_frame
  await get_tree().physics_frame
  preload("res://v660/inspect.gd").check_thresholds(surface,scene.get_world_3d().direct_space_state,scene)
 if "DC35" in targets:
  await get_tree().physics_frame
  await get_tree().physics_frame
  if not preload("res://v660/wekslarska17.gd").probes(scene.get_world_3d().direct_space_state):
   push_error("Wekslarska 17 pavement")
   get_tree().quit(2)
   return
 if "DC36" in targets:
  await get_tree().physics_frame
  await get_tree().physics_frame
  if not preload("res://v660/wekslarska19.gd").probes(scene.get_world_3d().direct_space_state):
   push_error("Wekslarska 19 pavement")
   get_tree().quit(2)
   return
 if group_name=="hotel":
  if not preload("res://v660/zakatna19.gd").probes(scene.get_world_3d().direct_space_state):
   push_error("Zakatna 19 access")
   get_tree().quit(2)
   return
 if group_name=="gate17":
  if not preload("res://v660/zydowska17.gd").probes(scene.get_world_3d().direct_space_state):
   push_error("Zydowska 17 access")
   get_tree().quit(2)
   return
 if group_name=="heritage":
  if not preload("res://v660/rybny.gd").probes(scene.get_world_3d().direct_space_state):
   push_error("Zydowska 8 access")
   get_tree().quit(2)
   return
 if group_name in ["gable12","lanepair"]:
  if not preload("res://v660/zydowska12.gd").probes(scene.get_world_3d().direct_space_state):
   push_error("Zydowska 12 access")
   get_tree().quit(2)
   return
 if group_name in ["inn","innroof","lanepair"]:
  if not preload("res://v660/zydowska16.gd").probes(scene.get_world_3d().direct_space_state):
   push_error("Zydowska 16 access")
   get_tree().quit(2)
   return
  if not preload("res://v660/skwer.gd").probes(scene.get_world_3d().direct_space_state):
   push_error("Skwer Starej Synagogi")
   get_tree().quit(2)
   return
 if "DD16" in targets:
  if not preload("res://v660/florence.gd").probes(scene.get_world_3d().direct_space_state):
   push_error("Zydowska 18-20")
   get_tree().quit(2)
   return
 if "DCF6" in targets:
  if not preload("res://v660/zydowska19.gd").probes(scene.get_world_3d().direct_space_state):
   push_error("Zydowska 19 access")
   get_tree().quit(2)
   return
 if "DCF3" in targets:
  await get_tree().physics_frame
  await get_tree().physics_frame
  if not preload("res://v660/kreta10.gd").probes(scene.get_world_3d().direct_space_state):
   push_error("Kręta 10 thresholds")
   get_tree().quit(2)
   return
 if "E092" in targets and "DD16" not in targets:
  await get_tree().physics_frame
  await get_tree().physics_frame
  if not preload("res://v660/ogrod22.gd").probes(scene.get_world_3d().direct_space_state):
   push_error("Garden access or frontage failed")
   get_tree().quit(2)
   return
 if "BP4" in targets:
  await get_tree().physics_frame
  await get_tree().physics_frame
  if not scene.has_node("BP4_Sundial") or not preload("res://v660/pilznenska4.gd").probes(scene.get_world_3d().direct_space_state):
   push_error("BP4 threshold or yard inaccessible")
   get_tree().quit(2)
   return
 if group_name in ["shop47","roof47"]:
  var checked=await check_steps47()
  if not checked:
   push_error("E093 step or door collision")
   get_tree().quit(2)
   return
 if group_name.begins_with("mos"):
  await get_tree().physics_frame
  await get_tree().physics_frame
  for key in targets:
   var lot=scene.get_node("Lot_"+key)
   if not lot.has_node("Envelope") or lot.get_node("Envelope").mesh.get_surface_count()<2 or not lot.find_children("*","CollisionShape3D",false,false):
    push_error("Missing walls, roof or collision "+key)
    get_tree().quit(2)
    return
  var center=SCOPES[group_name][1]
  var ground=scene.get_world_3d().direct_space_state
  if "osm-221183006" in targets:
   var shots=0
   for edge in [[-324.914,39.61,-321.07,39.007,"Lot_osm-221183006"],[-323.25,26.,-327.42,30.20,"MOS_112_Screen"]]:
    var a=Vector3(edge[0],0.,edge[1])
    var b=Vector3(edge[2],0.,edge[3])
    for step in range(1,10):
     var p=a.lerp(b,step*.1)
     p.y=preload("res://v660/promenade.gd").floor_sample(scene,p)
     var normal=a.direction_to(b).cross(Vector3.UP)
     for y in [.45,1.52,2.45]:
      var start=p+Vector3.UP*y
      var hit=ground.intersect_ray(PhysicsRayQueryParameters3D.create(start+normal*.57,start-normal*.57))
      if not hit or hit.collider.name!=edge[4]:
       push_error("Yard wall or screen missing "+str(start))
       get_tree().quit(2)
       return
      shots+=1
   for j in 36:
    var p=Vector3(-324.16+.032*j,0.,30.6+j*.21)
    p.y=preload("res://v660/promenade.gd").floor_sample(scene,p)
    var hit=ground.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*7.,p-Vector3.UP*.1))
    if not hit or absf(hit.position.y-p.y)>.035:
     push_error("Covered yard "+str(p))
     get_tree().quit(2)
     return
   var residual=0.
   for ix in 3:
    for iz in 3:
     var p=Vector3(-324.+ix,-10.729+.015*(ix-1),37.+iz*.65)
     var hit=ground.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*.28,p-Vector3.UP*.28))
     if not hit or absf(hit.position.y-p.y)>.032:
      push_error("112 courtyard crossfall "+str(p))
      get_tree().quit(2)
      return
     residual=maxf(residual,absf(hit.position.y-p.y))
   print("TW_MOS crossfall 9 ",residual)
   var guard=scene.get_node("MOS_112_Screen")
   var probe=PhysicsShapeQueryParameters3D.new()
   var person=CapsuleShape3D.new()
   person.height=1.76
   person.radius=.38
   probe.shape=person
   for k in 2:
    var sign0=1. if k else -1.
    var p=guard.to_global(Vector3(sign0*2.914,0.,0.))
    var n=guard.basis.z*.26
    var ray=ground.intersect_ray(PhysicsRayQueryParameters3D.create(p+n,p-n))
    if not ray or ray.collider!=guard:
     push_error("Open end on enclosure "+str(sign0))
     get_tree().quit(2)
     return
    for j in 48:
     var foot=guard.to_global(Vector3(sign0*(2.94-j*.1225),0.,1.02))
     foot.y=preload("res://v660/promenade.gd").floor_sample(scene,foot)
     probe.transform=Transform3D(Basis.IDENTITY,foot+Vector3.UP*.96)
     probe.motion=guard.basis.x*(-sign0*.1225)
     if ground.intersect_shape(probe,1) or ground.cast_motion(probe)[0]<1.:
      push_error("Blocked enclosure approach "+str(foot))
      get_tree().quit(2)
      return
   print("TW_MOS screen 2 96")
   var roof=scene.get_node("Lot_osm-221183006/Envelope").mesh
   var vertices=roof.surface_get_arrays(1)[Mesh.ARRAY_VERTEX]
   var base=preload("res://v660/promenade.gd").floor_sample(scene,Vector3(-323.13,0,37.93))
   var surface_area=0.
   for j in range(0,vertices.size(),3):
    surface_area+=absf((vertices[j+1]-vertices[j]).cross(vertices[j+2]-vertices[j]).y)*.5
   var low=INF
   var high=-INF
   for v in vertices:
    low=minf(low,v.y-base)
    high=maxf(high,v.y-base)
   if absf(surface_area-16.96)>.04 or absf(low-2.65)>.04 or absf(high-3.05)>.04:
    push_error("112 roof discrepancy "+str([surface_area,low,high]))
    get_tree().quit(2)
    return
   print("TW_MOS footprint ",surface_area," ",low," ",high)
   print("TW_MOS yard ",shots," 36")
  if "E0CF" in targets:
   var lot=scene.get_node("Lot_E0CF")
   var sweep=PhysicsShapeQueryParameters3D.new()
   var cap=CapsuleShape3D.new()
   cap.height=1.76
   cap.radius=.38
   sweep.shape=cap
   var clear=0
   var walls=0
   var faces=scene.get_node("MOS_E0CF").mesh.get_faces()
   for edge in [[Vector3(-304.25,0.,22.85),Vector3(-323.28,0.,25.81),[2.19,5.75,9.63,13.51,17.07]],[Vector3(-302.12,0.,35.92),Vector3(-304.25,0.,22.85),[6.379,9.282]]]:
    var along=edge[0].direction_to(edge[1])
    var outward=along.cross(Vector3.UP)
    # Recover the top edges of the individual stone courses from the baked mesh.
    var ranges=[]
    for i in range(0,faces.size(),3):
     var a=faces[i]-edge[0]
     if a.y> -9.45 or a.y< -10.67:continue
     var b=faces[i+1]-edge[0]
     var c=faces[i+2]-edge[0]
     if absf(a.y-b.y)>.001 or absf(a.y-c.y)>.001:continue
     var reach=maxf(a.dot(outward),maxf(b.dot(outward),c.dot(outward)))
     if minf(absf(reach-.1775),absf(reach-.3545))>.002:continue
     var x=a.dot(along)
     var u=b.dot(along)
     var v=c.dot(along)
     ranges.append([minf(x,minf(u,v)),maxf(x,maxf(u,v)),a.y])
    var levels=[]
    for j in 40:
     var p=edge[0].lerp(edge[1],(j+.5)/40.)+outward*.295
     var floor_hit=ground.intersect_ray(PhysicsRayQueryParameters3D.create(p-Vector3.UP*9.4,p-Vector3.UP*12.))
     if not floor_hit:
      push_error("No ground near plinth "+str(p))
      get_tree().quit(2)
      return
     var h=-INF
     var station=(p-edge[0]).dot(along)
     for segment in ranges:
      if segment[0]<=station and station<=segment[1]:h=maxf(h,segment[2])
     if not is_finite(h):
      push_error("Plinth not found "+str(p))
      get_tree().quit(2)
      return
     levels.append(snappedf(h-floor_hit.position.y,.001))
    print("TW_MOS plinth ",levels.size()," ",levels.min()," ",levels.max())
    for dist in edge[2]:
     var q=edge[0]+along*dist
     q.y=preload("res://v660/promenade.gd").floor_sample(scene,q+outward)+1.55
     var hit=ground.intersect_ray(PhysicsRayQueryParameters3D.create(q+outward,q-outward))
     if hit.get("collider")!=lot or q.distance_to(hit.position)>.09:
      push_error("Missing wall "+str(q))
      get_tree().quit(2)
      return
     walls+=1
    for j in 40:
     var q=edge[0].lerp(edge[1],j/40.)+outward*1.12
     q.y=preload("res://v660/promenade.gd").floor_sample(scene,q)+.98
     sweep.transform=Transform3D(Basis.IDENTITY,q)
     sweep.motion=(edge[1]-edge[0])/40.
     if ground.intersect_shape(sweep,1) or ground.cast_motion(sweep)[0]<.999:
      push_error("Obstructed facade "+str(q))
      get_tree().quit(2)
      return
     clear+=1
   var doors=scene.entrance_points.get("E0CF",[])
   if doors.size()!=1 or doors[0][1].z<.92:
    push_error("Unexpected courtyard entrance "+str(doors))
    get_tree().quit(2)
    return
   var rear=doors[0]
   var sill=rear[0]-Vector3.UP*rear[3]*.5
   if absf(sill.x+313.174)>.04 or absf(sill.z-37.723)>.04:
    push_error("Rear axis moved "+str(sill))
    get_tree().quit(2)
    return
   var deviation=0.
   for i in 5:
    for offset in [.57,1.02,1.47]:
     var q=sill+rear[1]*offset+rear[2]*(i-2)*.28
     var hit=ground.intersect_ray(PhysicsRayQueryParameters3D.create(q+Vector3.UP,q-Vector3.UP))
     if not hit:
      push_error("Missing apron")
      get_tree().quit(2)
      return
     deviation=maxf(deviation,absf(q.y-hit.position.y))
   var corners=[Vector3(-302.,0.,21.8),Vector3(-301.6,0.,26.),Vector3(-300.17,0.,37.38),Vector3(-303.,0.,39.17),Vector3(-312.87,0.,39.63),sill+rear[1]*.83]
   var previous=corners[0]
   previous.y=preload("res://v660/promenade.gd").floor_sample(scene,previous)+.94
   for k in range(1,corners.size()):
    for j in range(1,33):
     var p=corners[k-1].lerp(corners[k],j/32.)
     p.y=preload("res://v660/promenade.gd").floor_sample(scene,p)+.94
     sweep.transform=Transform3D(Basis.IDENTITY,previous)
     sweep.motion=p-previous
     if ground.intersect_shape(sweep,1) or ground.cast_motion(sweep)[0]<.999 or absf(p.y-previous.y)>.12:
      push_error("Blocked entry from street "+str(previous))
      get_tree().quit(2)
      return
     previous=p
   print("TW_MOS access 160")
   print("TW_MOS rear 15 ",deviation," ",sill)
   if deviation>.16:
    push_error("Courtyard mismatch")
    get_tree().quit(2)
    return
   print("TW_MOS kana ",walls," ",clear," ",scene.has_node("MOS_E0CF"))
  if group_name in ["mos14","mos13","mosbend","mos15","mosrow","mos16","moscorner","mos2a","mosstar"]:
   var sweep=PhysicsShapeQueryParameters3D.new()
   var shape=CapsuleShape3D.new()
   shape.radius=.38
   shape.height=1.76
   sweep.shape=shape
   var corners=[Vector3(-327.44,0.,30.08),Vector3(-345.26,0.,34.44),Vector3(-347.,0.,37.25),Vector3(-340.67,0.,63.71)]
   corners.append_array([Vector3(-340.54,0.,63.67),Vector3(-339.52,0.,68.21)])
   var walls=[0,1,2,4]
   var wall_names=["Lot_D7F4","MOS_Entry_D7F4"]
   if group_name in ["mos13","mosbend"]:
    corners=[Vector3(-379.43,0.,29.84),Vector3(-366.81,0.,24.97),Vector3(-366.87,0.,24.7),Vector3(-361.81,0.,22.88),Vector3(-362.98,0.,17.95),Vector3(-362.68,0.,17.87),Vector3(-364.39,0.,10.89)]
    walls=[0,2,3,5]
    wall_names=["Lot_E012"] # Includes the group test.
   if group_name in ["mos15","mosrow"]:
    corners=[Vector3(-402.68,0.,25.46),Vector3(-399.37,0.,37.20),Vector3(-379.35,0.,30.13)]
    walls=[0,1]
    wall_names=["Lot_DB29","MOS_Entry_DB29"]
   if group_name in ["mos16","moscorner"]:
    corners=[Vector3(-353.72,0.,51.69),Vector3(-356.98,0.,38.28),Vector3(-361.67,0.,39.89),Vector3(-361.77,0.,39.6),Vector3(-365.16,0.,40.77),Vector3(-365.06,0.,41.06),Vector3(-371.43,0.,43.25)]
    walls=[0,1,3,5]
    wall_names=["Lot_DF80","MOS_Entry_DF80"]
   if group_name in ["mos2a","mosstar"]:
    corners=[Vector3(-364.39,0.,10.89),Vector3(-364.97,0.,8.28),Vector3(-365.59,0.,5.7),Vector3(-365.88,0.,5.77),Vector3(-368.39,0.,-4.77)]
    walls=[0,1,3]
    wall_names=["Lot_E013"]
   for i in walls:
    var edge=corners[i].direction_to(corners[i+1])
    var normal=edge.cross(Vector3.UP)
    for k in 64:
     var p=corners[i].lerp(corners[i+1],(k+.5)/64.)
     p.y=preload("res://v660/promenade.gd").floor_sample(scene,p+normal)
     sweep.transform=Transform3D(Basis.IDENTITY,p+normal*1.172+Vector3.UP*.96)
     sweep.motion=edge*corners[i].distance_to(corners[i+1])/64.
     var ray=ground.intersect_ray(PhysicsRayQueryParameters3D.create(p+normal+Vector3.UP*2.,p-normal+Vector3.UP*2.))
     var floor_hit=ground.intersect_ray(PhysicsRayQueryParameters3D.create(p+normal*1.172+Vector3.UP*2.,p+normal*1.172-Vector3.UP*2.,1))
     if not floor_hit or not ray or not ray.collider.name in wall_names or ground.intersect_shape(sweep,1) or ground.cast_motion(sweep)[0]<1.:
      push_error(group_name+" geometry "+str([i,k,p,ray.get("collider"),floor_hit.get("position"),ground.intersect_shape(sweep,1),ground.cast_motion(sweep)]))
      get_tree().quit(2)
      return
  if group_name in ["mos13","mosbend"]:
   var wing=scene.get_node("MOS_E012")
   var top=-INF
   var envelope=scene.get_node("Lot_E012/Envelope").mesh
   for v in envelope.surface_get_arrays(1)[Mesh.ARRAY_VERTEX]:top=maxf(top,v.y)
   var foot=preload("res://v660/promenade.gd").floor_sample(scene,Vector3(-361.02,0.,23.49))
   var joins=wing.get_meta("joins")
   var lights=wing.get_meta("dormers")
   var verts=wing.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
   var valid=absf(top-foot-26.45)<.08 and joins.size()==5 and lights.size()==5
   var levels=[5.41,9.02,12.62,16.21,19.81]
   for i in joins.size():
    var p=joins[i]
    var overlap=0
    for v in verts:
     if v.distance_squared_to(p)<.000001:overlap+=1
    if overlap<4 or absf(p.y-foot+.59-levels[i])>.035:valid=false
   for p in lights:
    if absf(p.y-foot+.59-22.63)>.05:valid=false
   if not valid:
    push_error("Starowolskiego mismatch "+str([top,foot,joins,lights]))
    get_tree().quit(2)
    return
   print("TW_MOS tower 256 256 5 5 ",top-foot)
  if group_name in ["mos16","moscorner"]:
   var roof=scene.get_node("Lot_DF80/Envelope").mesh
   var high=-INF
   for v in roof.surface_get_arrays(1)[Mesh.ARRAY_VERTEX]:high=maxf(high,v.y)
   var floor0=preload("res://v660/promenade.gd").floor_sample(scene,Vector3(-363.42,0.,39.82))
   if absf(high-floor0-14.42)>.025:
    push_error("DF80 eave datum changed")
    get_tree().quit(2)
    return
   var arc=PhysicsShapeQueryParameters3D.new()
   var cap=CapsuleShape3D.new()
   cap.height=1.76
   cap.radius=.38
   arc.shape=cap
   var origin=Vector3(-356.98,0.,38.28)
   for i in 48:
    var angle=lerpf(-1.9015,-.2385,i/48.)
    var q=origin+Vector3(cos(angle),0.,sin(angle))*1.172
    q.y=preload("res://v660/promenade.gd").floor_sample(scene,q)
    arc.motion=Vector3(-sin(angle),0.,cos(angle))*.043
    arc.transform=Transform3D(Basis.IDENTITY,q+Vector3.UP*.96)
    if ground.intersect_shape(arc,1) or ground.cast_motion(arc)[0]<.999:
     push_error("Blocked DF80 arc "+str(i))
     get_tree().quit(2)
     return
   var step=scene.get_node("DF80_Step")
   var delta=step.position.y+step.get_child(0).shape.size.y*.5-floor0
   if delta<.09 or delta>.19:
    push_error("DF80 step "+str(delta))
    get_tree().quit(2)
    return
   print("TW_MOS corner 256 256 ",high-floor0)
   print("TW_MOS arc 48 ",delta)
   if group_name=="moscorner":
    var first=Vector3(-355.52,0.,52.4)
    var end=Vector3(-362.4,0.,55.1)
    var outward=Vector3(.929,0.,.37).normalized()
    for i in 32:
     var q=first.lerp(end,(i+.5)/32.)
     q.y=preload("res://v660/promenade.gd").floor_sample(scene,q)+1.62
     var hit=ground.intersect_ray(PhysicsRayQueryParameters3D.create(q+Vector3.UP*.15+Vector3(.14,0.,.36),q+Vector3.UP*.15-Vector3(.14,0.,.36)))
     if not hit or not hit.collider.name in ["Lot_DF7E","Lot_DF80"]:
      push_error("Open DF80/DF7E wall "+str(i))
      get_tree().quit(2)
      return
    for i in 64:
     var p=Vector3(-354.61,0.,49.).lerp(Vector3(-352.95,0.,57.),i/64.)+outward*1.65
     p.y=preload("res://v660/promenade.gd").floor_sample(scene,p)
     arc.motion=Vector3(.026,0.,.125)
     arc.transform=Transform3D(Basis.IDENTITY,p+Vector3.UP*.98)
     if ground.intersect_shape(arc,1) or ground.cast_motion(arc)[0]<.999:
      push_error("Blocked DF80/DF7E footway "+str(i))
      get_tree().quit(2)
      return
    print("TW_MOS party 32 64")
  if group_name in ["mos2a","mosstar"]:
   var decks=scene.get_node("MOS_E013").get_meta("slabs")
   var walk=preload("res://v660/promenade.gd").floor_sample(scene,Vector3(-365.81,0.,.32))
   var roof=scene.get_node("Lot_E013/Envelope").mesh
   var vertices=roof.surface_get_arrays(1)[Mesh.ARRAY_VERTEX]
   var eave=INF
   var ridge=-INF
   var fold=INF
   for v in vertices:
    eave=minf(eave,v.y-walk)
    ridge=maxf(ridge,v.y-walk)
    if absf(v.y-walk-22.36)<.06:fold=v.y-walk
   if absf(eave-20.28)>.06 or absf(ridge-22.90)>.06 or not is_finite(fold):
    push_error("E013 roof section "+str([eave,fold,ridge]))
    get_tree().quit(2)
    return
   var a2=Vector3(-365.59,walk+1.,5.7)
   var b2=Vector3(-365.88,walk+1.,5.77)
   var step=a2.lerp(b2,.5)
   var lateral=a2.direction_to(b2).cross(Vector3.UP)
   var hit=ground.intersect_ray(PhysicsRayQueryParameters3D.create(step+lateral*.28,step-lateral*.28))
   if not hit or hit.collider.name!="Lot_E013" or hit.position.distance_to(step)>.02:
    push_error("E013 return "+str(hit))
    get_tree().quit(2)
    return
   # Check all bottom corners of the shared shaft against the
   # minimum measured roof at its west end (21.24 m above datum).
   var bottom={}
   var stack_verts=scene.get_node("MOS_E013").mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
   var stack_origin=Vector2(-375.7,11.25)
   for v in stack_verts:
    if Vector2(v.x,v.z).distance_to(stack_origin)<1.27 and v.y-walk<20.76 and v.y-walk>19.6:
     bottom[Vector2(v.x,v.z).snapped(Vector2(.01,.01))]=true
   if bottom.size()!=4:
    push_error("Unsupported shared stack "+str(bottom))
    get_tree().quit(2)
    return
   print("TW_MOS section ",eave," ",fold," ",ridge)
   if decks.size()!=4:
    push_error("Wrong E013 balcony count")
    get_tree().quit(2)
    return
   for i in 4:
    var p=decks[i]
    var expected=Vector3(-366.02,walk+[5.14,8.68,12.26,15.83][i],.37)
    if p.distance_to(expected)>.26:
     push_error("E013 scan mismatch "+str(p)+" "+str(expected))
     get_tree().quit(2)
     return
   print("TW_MOS wing 192 192 ",walk)
  if group_name=="mos14":
   var crown=-INF
   var envelope=scene.get_node("Lot_D7F4/Envelope").mesh
   for v in envelope.surface_get_arrays(1)[Mesh.ARRAY_VERTEX]:crown=maxf(crown,v.y)
   var entry=scene.get_node("MOS_Entry_D7F4")
   var relative=crown-entry.position.y+entry.get_child(0).shape.size.y*.5
   if absf(relative-23.25)>.07:
    push_error("Wrong roof level "+str(relative))
    get_tree().quit(2)
    return
   print("TW_MOS ridge ",relative)
   print("TW_MOS clinic 256 256")
  if group_name in ["mos15","mosrow"]:
   var roof=scene.get_node("Lot_DB29/Envelope").mesh
   var max_y=-INF
   for v in roof.surface_get_arrays(1)[Mesh.ARRAY_VERTEX]:max_y=maxf(max_y,v.y)
   var body=scene.get_node("MOS_Entry_DB29")
   var delta=max_y-body.position.y+body.get_child(0).shape.size.y*.5
   var width=INF
   if group_name=="mosrow":
    for k in 20:
     var p=Vector3(-400.84,-10.72,37.28).lerp(Vector3(-404.05,-10.72,26.16),k/19.)
     var line=Vector3(3.13,0.,-.92)
     var west=ground.intersect_ray(PhysicsRayQueryParameters3D.create(p,p-line))
     var east=ground.intersect_ray(PhysicsRayQueryParameters3D.create(p,p+line))
     if not west or not east or west.collider.name!="Lot_E00F" or east.collider.name!="Lot_DB29":
      push_error("Missing or blocked driveway "+str([p,west,east]))
      get_tree().quit(2)
      return
     width=minf(width,east.position.distance_to(west.position))
    var drive=PhysicsShapeQueryParameters3D.new()
    var vehicle=BoxShape3D.new()
    vehicle.size=Vector3(1.86,1.52,4.27)
    drive.shape=vehicle
    var u=Vector3(-400.71,0.,37.72)
    var v=Vector3(-404.05,0.,26.16)
    for k in 64:
     var p=u.lerp(v,k/64.)
     p.y=preload("res://v660/promenade.gd").floor_sample(scene,p)+1.074
     drive.transform=Transform3D(Basis.looking_at(v-u),p)
     drive.motion=(v-u)/64.
     if ground.intersect_shape(drive,1) or ground.cast_motion(drive)[0]<.999:
      push_error("Driveway clearance "+str([k,p,ground.intersect_shape(drive,1)]))
      get_tree().quit(2)
      return
    print("TW_MOS gap 20 64 ",width)
   if width<2.7 or absf(delta-8.81)>.09:
    push_error("No 15 mismatch "+str([width,delta]))
    get_tree().quit(2)
    return
   print("TW_MOS shutters 128 128 ",delta)
  if group_name in ["mos9","mos10","mos7","mosrail","mos14","mos15","mosrow","mos16","moscorner"]:
   var id=targets[0]
   var visual="Lot_"+id+"/Envelope" if group_name=="mosrail" else "MOS_"+id
   if not scene.has_node(visual) or not scene.has_node("MOS_Entry_"+id):
    push_error("Missing specific entrance "+id)
    get_tree().quit(2)
    return
   var door=scene.get_node("MOS_Entry_"+id)
   var threshold=door.position-Vector3.UP*door.get_child(0).shape.size.y*.5
   var front=door.basis.z
   if group_name=="mosrail":
    var cap=CapsuleShape3D.new()
    cap.radius=.38
    cap.height=1.76
    var sweep=PhysicsShapeQueryParameters3D.new()
    sweep.shape=cap
    for i in 28:
     var q=threshold+front*(.5+.15*i)
     q.y=preload("res://v660/promenade.gd").floor_sample(scene,q)+.98
     sweep.transform=Transform3D(Basis.IDENTITY,q)
     sweep.motion=front*.151
     if ground.intersect_shape(sweep,1) or ground.cast_motion(sweep)[0]<.999:
      push_error("Hut blocked at "+str(q))
      get_tree().quit(2)
      return
    print("TW_MOS hut_clearance 28")
   var error=0.
   for offset in [.45,.85,1.3]:
    var point=threshold+front*offset
    var ray=ground.intersect_ray(PhysicsRayQueryParameters3D.create(point+Vector3.UP,point-Vector3.UP))
    if not ray:
     push_error("No approach")
     get_tree().quit(2)
     return
    error=maxf(error,absf(ray.position.y-threshold.y))
   var wall=ground.intersect_ray(PhysicsRayQueryParameters3D.create(door.position+front,door.position-front))
   print("TW_MOS approach ",id," ",error," ",wall.get("collider")==door)
   if error>.19 or wall.get("collider")!=door:
    push_error("Door mismatch")
    get_tree().quit(2)
    return
  if group_name=="mosfork":
   var sweep=PhysicsShapeQueryParameters3D.new()
   var cap=CapsuleShape3D.new()
   cap.height=1.76
   cap.radius=.38
   sweep.shape=cap
   var rot=Basis(Vector3.UP,.109)
   for side in [-1.46,0.,1.46]:
    for k in 128:
     var p=Vector3(-1601.14,0.,-254.74)+rot.x*side+rot.z*(k*.1875-12.)
     p.y=preload("res://v660/promenade.gd").floor_sample(scene,p)
     var hit=ground.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*.31,p-Vector3.UP*.31))
     sweep.motion=rot.z*.1875
     sweep.transform=Transform3D(Basis.IDENTITY,p+Vector3.UP*.971)
     if not hit or absf(hit.position.y-p.y)>.025 or ground.intersect_shape(sweep,1) or ground.cast_motion(sweep)[0]<.999:
      push_error("Refuge approach "+str(p))
      get_tree().quit(2)
      return
   var car=BoxShape3D.new()
   car.size=Vector3(1.94,1.56,4.76)
   sweep.shape=car
   var curve=Curve3D.new()
   for pair in [[-1610.,-240.],[-1610.7,-248.1],[-1611.7,-252.1],[-1614.,-256.],[-1617.,-258.],[-1620.2,-258.4],[-1636.8,-256.2]]:
    curve.add_point(Vector3(pair[0],0.,pair[1]))
   for k in 200:
    var s=curve.get_baked_length()*k/200.
    var p=curve.sample_baked(s)
    sweep.motion=curve.sample_baked(curve.get_baked_length()*(k+1)/200.)-p
    var u=curve.sample_baked(minf(curve.get_baked_length(),s+1.6))-curve.sample_baked(maxf(s-1.6,0.))
    p.y=preload("res://v660/promenade.gd").floor_sample(scene,p)
    sweep.transform=Transform3D(Basis.looking_at(u.normalized()),p+Vector3.UP*1.04)
    if ground.intersect_shape(sweep,1) or ground.cast_motion(sweep)[0]<.999:
     push_error("Left turn body clearance "+str(p))
     get_tree().quit(2)
     return
   print("TW_MOS refuge 384 200")
  var sampled=0
  var probes=JSON.parse_string(FileAccess.get_file_as_string("res://v660/moscickiego/roads.json")).axis
  if group_name=="mosfork":
   probes=[]
   for link in JSON.parse_string(FileAccess.get_file_as_string("res://v660/moscickiego/roads.json")).links:
    if link[0] not in ["173067542","173066536"]:continue
    for i in range(1,link[3].size()):
     var a=link[3][i-1]
     var b=link[3][i]
     for k in 10:probes.append([lerpf(a[0],b[0],k*.1),lerpf(a[1],b[1],k*.1)])
  if group_name in ["moslife","mos03"]:
   var north=group_name=="mos03"
   var id="T44" if north else "4958532749"
   if not scene.has_node("Shelter_"+id):
    push_error("Missing shelter mesh "+id)
    get_tree().quit(2)
    return
   var query=PhysicsShapeQueryParameters3D.new()
   var cap=CapsuleShape3D.new()
   cap.height=1.76
   cap.radius=.38
   query.shape=cap
   var stop_x=-1013. if north else -891.23
   var gradient=.123 if north else -.0074
   for z in ([58.74,55.75] if north else [87.655,90.48]):
    for i in 80:
     var dx=i*.125-5.
     var p=Vector3(stop_x+dx,0.,z+dx*gradient)
     var q=p+Vector3(.125,0.,.125*gradient)
     p.y=preload("res://v660/promenade.gd").floor_sample(scene,p)
     q.y=preload("res://v660/promenade.gd").floor_sample(scene,q)
     var ray=ground.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*.15,p-Vector3.UP*.15))
     query.motion=q-p
     query.transform=Transform3D(Basis.IDENTITY,p+Vector3.UP*.949)
     if not ray or absf(ray.position.y-p.y)>.025 or ground.intersect_shape(query,1) or ground.cast_motion(query)[0]<.999:
      push_error("Shelter route blocked "+str(p))
      get_tree().quit(2)
      return
   print("TW_MOS shelter_paths ",id," 80 80")
  if group_name in ["mosjoin","moslife"]:
   for x in [-881.,-880.1,-880.,-879.9,-879.]:
    for offset in [-4.4,0.,4.4]:probes.append([x,81.18+offset])
  if group_name=="moswest":
   var cap=CapsuleShape3D.new()
   cap.height=1.76
   cap.radius=.38
   var query=PhysicsShapeQueryParameters3D.new()
   query.shape=cap
   var samples=0
   var paths=JSON.parse_string(FileAccess.get_file_as_string("res://v660/moscickiego/roads.json")).paths
   for path in paths:
    if path[0] not in ["527082558","1020116967","1046152180"]:continue
    for j in range(1,path[1].size()):
     var a=path[1][j-1]
     var b=path[1][j]
     var start=Vector3(a[0],0.,a[1])
     var end=Vector3(b[0],0.,b[1])
     var steps=ceili(start.distance_to(end)*4.)
     for k in steps:
      var p=start.lerp(end,k/float(steps))
      if absf(p.x+1831.83)>8.:continue
      p.y=preload("res://v660/promenade.gd").floor_sample(scene,p)+.98
      for sign0 in [-1.,1.]:
       query.transform=Transform3D(Basis.IDENTITY,p)
       query.motion=start.direction_to(end)*sign0*.26
       if ground.intersect_shape(query,1) or ground.cast_motion(query)[0]<.999:
        push_error("Blocked PKP footway "+str(p))
        get_tree().quit(2)
        return
       samples+=1
   print("TW_MOS footways ",samples)
   if samples<240:
    get_tree().quit(2)
    return
   for x in [-1833.,-1832.,-1831.,-1830.]:
    for z in [-255.,-252.6,-250.]:probes.append([x,z])
   for j in 18:
    for dz in [-1.5,0.,1.82]:probes.append([-1864.348+j,-275.21+.125*j+dz])
  for p in probes:
   var q=Vector3(p[0],0.,p[1])
   if q.distance_to(Vector3(center[0],0.,center[1]))>(140. if group_name=="mosfork" else 33. if group_name=="moswest" else 26.):continue
   var y=preload("res://v660/promenade.gd").floor_sample(scene,q)
   var hit=ground.intersect_ray(PhysicsRayQueryParameters3D.create(q+Vector3.UP*(y+1.),q+Vector3.UP*(y-1.)))
   if not hit or absf(hit.position.y-y)>.025:
    push_error("Carriageway mismatch "+str(q))
    get_tree().quit(2)
    return
   sampled+=1
  print("TW_MOS physical ",sampled)
  if not sampled:
   get_tree().quit(2)
   return
 if group_name in ["moscross","mosreverse"]:
  var life=preload("res://v660/moscickiego/life.gd").new()
  life.setup(scene)
  var eye=Camera3D.new()
  surface.add_child(eye)
  eye.position=Vector3(-802,-12.,83.)
  var settings={"people":2,"people_pct":46,"traffic":1,"traffic_pct":30,"season":2}
  var crossing=life.walkers.filter(func(w):return w.role=="cross" and absf(w.s-life.at_node(42))<.1)[0]
  if group_name=="mosreverse":
   crossing.progress=crossing.high
   crossing.dir=-1.
   crossing.position=life.target(crossing,crossing.high)
  crossing.pause=1.
  for lane in life.lanes:
   var s=lane.path.get_closest_offset(Vector3(-802.,-14.,83.))
   lane.acquire(s-20.)
  var gap=INF
  var started={}
  var stopped={}
  var resumed={}
  var clearance=INF
  var frames=1620 if DisplayServer.get_name()=="headless" else 405
  for k in frames:
   life.simulate(1./60.,eye,settings,0.)
   if k%12==0:await get_tree().physics_frame
   for lane in life.lanes:
    var v=lane.vehicles[0]
    var q=v.node.to_local(crossing.position)
    var dims=preload("res://v660/models.gd").dimensions(v.index)
    var distance=Vector2(maxf(0.,absf(q.x)-dims.x*.5),maxf(0.,absf(q.z)-dims.z*.5)).length()
    gap=minf(gap,distance)
    if v.speed>1.:started[v.node]=true
    if started.has(v.node) and v.speed<.05 and v.s>0.:
     stopped[v.node]=true
     clearance=minf(clearance,q.z-dims.z*.5-2.)
    if stopped.has(v.node) and life.crossed==0 and v.speed>.12:
     push_error("Early restart on occupied crossing")
     get_tree().quit(2)
     return
    if stopped.has(v.node) and life.crossed>0 and v.speed>1.:resumed[v.node]=true
  print("TW_MOS yielding ",started.size()," ",stopped.size()," ",resumed.size()," ",clearance)
  print("TW_MOS crossing ",frames," ",life.crossed," ",life.brakes," ",gap," ",stopped.size()==2," ",resumed.size()==2)
  if gap<.35 or (frames==1620 and (life.crossed<1 or life.brakes==0 or clearance<1.50 or stopped.size()!=2 or resumed.size()!=2)):
   push_error("Failed to yield at Pułaskiego")
   get_tree().quit(2)
   return
  eye.queue_free()
 if group_name in ["moslife","mos03"]:
  var life=preload("res://v660/moscickiego/life.gd").new()
  life.setup(scene)
  var eye=Camera3D.new()
  surface.add_child(eye)
  eye.position=Vector3(-881,-12.,81.) if group_name=="moslife" else Vector3(-1013.,-12.,66.)
  var settings={"people":2,"people_pct":46,"traffic":1,"traffic_pct":30,"season":2}
  for lane in life.lanes:
   var s=lane.path.get_closest_offset(eye.position)
   lane.acquire(s-20.)
  var anchor=life.at_node(44) if group_name=="moslife" else life.station.get_closest_offset(eye.position)
  var test=PhysicsShapeQueryParameters3D.new()
  var body=CapsuleShape3D.new()
  body.radius=.38
  body.height=1.76
  test.shape=body
  var north=group_name=="mos03"
  var waiting=life.walkers.filter(func(w):return w.role=="wait" and w.position.distance_to(eye.position)<19.)
  if waiting.size()!=1:
   push_error("Missing waiting person")
   get_tree().quit(2)
   return
  var ground=scene.get_world_3d().direct_space_state
  test.transform=Transform3D(Basis.IDENTITY,waiting[0].position+Vector3.UP*.94)
  if ground.intersect_shape(test,1):
   push_error("Passenger in shelter furniture")
   get_tree().quit(2)
   return
  var s0=life.station.get_closest_offset(waiting[0].position)
  for drift in [-.32,.32]:
   var w={"role":"walk","side":1 if north else -1,"drift":drift}
   for step in 100:
    var s=s0+(step-50)*.136
    var p=life.target(w,s)
    var q=life.target(w,s+.137)
    test.transform=Transform3D(Basis.IDENTITY,p+Vector3.UP*.94)
    test.motion=q-p
    if ground.intersect_shape(test,1) or ground.cast_motion(test)[0]<.999:
     push_error("Walker lane blocked "+str(p))
     get_tree().quit(2)
     return
  print("TW_MOS shelter_users 1 200")
  for i in [0,1]:
   var w=life.walkers[i]
   w.s=anchor-6.*i
   w.progress=w.s
   w.low=w.s-20.
   w.high=w.s+20.
   w.position=life.target(w,w.s)
  life.scan(eye,settings)
  var old=life.walkers[0].position
  var car=life.lanes[0].vehicles[0].node
  var before=car.position
  for k in 75:
   life.simulate(1./60.,eye,settings,0.)
   if k%10==0:await get_tree().physics_frame
  var n=life.walkers.filter(func(w):return w.actor!=null).size()
  for w in life.walkers:
   if not w.actor:continue
   var p=w.actor.global_position
   var ray=scene.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*.15,p-Vector3.UP*.15,1))
   if not ray or absf(ray.position.y-p.y)>.04:
    push_error("Unsupported pedestrian "+str(w.id))
    get_tree().quit(2)
    return
  var travel=car.position.distance_to(before)
  var moved=life.walkers[0].position.distance_to(old)
  print("TW_MOS motion ",n," ",moved," ",travel)
  if n<3 or moved<.7 or travel<2.:
   push_error("No motion at Pułaskiego")
   get_tree().quit(2)
   return
  eye.queue_free()
 if group_name in ["mosgroup","mosstar","mosrail","baytower","baylas","baysow","bay8","bay6","bay68","bay4","bay468"]:
  if group_name=="mosgroup" and not rear_support():
   push_error("Missing E0D3 rear sidewalk")
   get_tree().quit(2)
   return
  await get_tree().physics_frame
  await get_tree().physics_frame
  if group_name in ["baytower","bay4","bay468"] and not preload("res://v660/moscickiego/four.gd").new().check4(scene):
   get_tree().quit(2)
   return
  if group_name in ["baytower","bay6","bay68","bay468"] and not preload("res://v660/moscickiego/six.gd").new().check6(scene):
   get_tree().quit(2)
   return
  for id in scene.entrance_points:
   for item in scene.entrance_points[id]:
    if item.size()!=4 or absf(item[1].dot(item[2]))>.001 or item[3]<1.8:
     push_error("Invalid door centre or basis "+str([id,item]))
     get_tree().quit(2)
     return
  preload("res://v660/inspect.gd").check_thresholds(surface,scene.get_world_3d().direct_space_state,scene)
 print("TW_SPOT built ",JSON.stringify(built)," ",Time.get_ticks_msec())
 if DisplayServer.get_name()=="headless":
  print("TW_SPOT geometry only ",views.size())
  get_tree().quit(0)
  return
 folder=OS.get_executable_path().get_base_dir().path_join("spot-"+group_name)
 if DirAccess.dir_exists_absolute(folder) or DirAccess.make_dir_absolute(folder)!=OK:
  get_tree().quit(2)
  return
 await capture()

# Verify actual collision planes and the floor of the recess before
# spending a GPU ticket. Short local terrain excludes the north end.
func check_lwfront():
 await get_tree().physics_frame
 await get_tree().physics_frame
 var space=scene.get_world_3d().direct_space_state
 if not space:
  push_error("Local physics world unavailable")
  return false
 var a=Vector3(424.87,0.,-137.32)
 var along=Vector3(17.95,0.,-5.69).normalized()
 var normal=along.cross(Vector3.UP)
 var samples=[]
 for item in scene.entrance_points["twL02"]:
  if item[1].dot(normal)<.999:continue
  var foot=item[0]-Vector3.UP*item[3]*.5
  for stride in [.46,.85,1.22]:
   var start=foot+normal*stride
   var back=space.intersect_ray(PhysicsRayQueryParameters3D.create(start+Vector3.UP*1.1,foot-normal*.24+Vector3.UP*1.1,1))
   var support=space.intersect_ray(PhysicsRayQueryParameters3D.create(start+Vector3.UP*.61,start-Vector3.UP*2.,1))
   if back.is_empty() or support.is_empty():
    push_error("Unsupported frontage "+str(start))
    return false
   var miss=back.position.distance_to(foot+Vector3.UP*1.1)
   var rise=foot.y-support.position.y
   samples.append([(foot-a).dot(along),(foot-a).dot(normal),stride,rise,miss])
 print("TW_LW_APPROACH ",JSON.stringify(samples))
 return samples.size()==9 and samples.all(func(v):return absf(v[3])<.2 and v[4]<.01)

# Read the survey resource as data, never instantiate the city. Keep
# only the door recess or the eight triangles of the E093 roof.
func survey_fragment(gable=false):
 var packed=load("res://world/district.glb")
 if not packed:return false
 var state=packed.get_state()
 var city=Node3D.new()
 city.name="City"
 surface.add_child(city)
 var transforms={}
 var found=0
 var center=Vector3(299.44,5.86,-244.455)
 var along=Vector3(3.8,0.,.51).normalized()
 var plane=along.cross(Vector3.UP)
 var at=Transform3D(Basis(along,Vector3.UP,plane),center).affine_inverse()
 var bounds=AABB(Vector3(-1.22,-1.7,-.97),Vector3(2.44,3.54,1.43))
 if gable:
  center=Vector3(393.596,14.18,-162.515)
  along=Vector3(-15.55,0.,5.82).normalized()
  plane=along.cross(Vector3.UP)
  at=Transform3D(Basis(along,Vector3.UP,plane),center).affine_inverse()
  bounds=AABB(Vector3(-8.63,-3.22,-5.85),Vector3(17.26,9.37,11.76))
 for i in state.get_node_count():
  var pose=Transform3D.IDENTITY
  var mesh=null
  for j in state.get_node_property_count(i):
   var key=state.get_node_property_name(i,j)
   if key=="transform":pose=state.get_node_property_value(i,j)
   if key=="mesh":mesh=state.get_node_property_value(i,j)
  if i>0:pose=transforms.get(state.get_node_path(i,true),Transform3D.IDENTITY)*pose
  transforms[state.get_node_path(i)]=pose
  if mesh==null or not str(state.get_node_name(i)).begins_with("Survey backdrop"):continue
  if not (at*pose*mesh.get_aabb()).intersects(bounds):continue
  var clip=SurfaceTool.new()
  clip.begin(Mesh.PRIMITIVE_TRIANGLES)
  var count=0
  var pts=mesh.get_faces()
  for k in range(0,pts.size(),3):
   var a=pose*pts[k]
   var b=pose*pts[k+1]
   var c=pose*pts[k+2]
   var tri=AABB(at*a,Vector3.ZERO).expand(at*b).expand(at*c).grow(.001)
   if not tri.intersects(bounds):continue
   if gable:
    if not bounds.has_point(at*a) or not bounds.has_point(at*b) or not bounds.has_point(at*c):continue
    plane=(c-a).cross(b-a).normalized()
    if plane.y<-.01:plane=-plane
    if count<24:print("TW_47_TILE ",a," ",b," ",c)
   elif count<12:print("TW_GATE_SOURCE ",state.get_node_name(i)," ",a," ",b," ",c)
   for p in [a,b,c]:
    clip.set_normal(plane)
    clip.add_vertex(p)
   count+=1
  if not count:continue
  var node=MeshInstance3D.new()
  node.name=state.get_node_name(i)
  node.mesh=clip.commit()
  node.mesh.surface_set_material(0,scene.material("b2a7a3",.86) if gable else scene.plaster)
  city.add_child(node)
  found+=count
 if gable:
  print("TW_47_TILE_COUNT ",found)
  return found==8
 print("TW_GATE_LEGACY ",found)
 if found!=3:return false
 preload("res://v660/rebase.gd").trim(scene,[])
 for original in city.get_children():
  var pts=original.mesh.get_faces()
  for k in range(0,pts.size(),3):
   if (pts[k+1]-pts[k]).cross(pts[k+2]-pts[k]).length_squared()>.00001:return false
 print("TW_GATE_CLEARED ",found)
 return true

# Read only the original faces of No.22. The adjoining party wall
# has the same plan coordinates but its bottom vertices are 9 cm lower.
# Extract the original slopes above the galleries, without creating any other lots.
func slopes(targets):
 var ring={}
 var counts={}
 for row in JSON.parse_string(FileAccess.get_file_as_string("res://v660/blocks.json")):
  if row[0] not in targets:continue
  var poly=PackedVector2Array()
  for v in row[1]:poly.append(Vector2(v[0],v[1]))
  ring[row[0]]=poly
  counts[row[0]]=0
 var state=load("res://world/district.glb").get_state()
 var poses={}
 var box=AABB(Vector3(309.,11.69,-225.),Vector3(61.,11.,36.))
 var weks="DC35" in targets
 var arch="E6DF" in targets or "DCF7" in targets or "E08D" in targets or "E08F" in targets or "DD16" in targets or "E090" in targets
 if arch:box=AABB(Vector3(360.,7.14,-172.),Vector3(26.,10.,27.))
 if "E090" in targets:box=AABB(Vector3(351.,11.18,-186.),Vector3(14.,11.,37.))
 if "E08F" in targets:box=AABB(Vector3(332.,14.61,-172.),Vector3(16.,10.,25.))
 if "E6DF" in targets:box=AABB(Vector3(384.,9.11,-96.),Vector3(13.,12.,16.))
 if "DCF7" in targets:box=AABB(Vector3(341.,10.21,-147.),Vector3(23.,13.,25.))
 if "E08D" in targets:box=AABB(Vector3(298.,10.21,-174.),Vector3(20.,12.,32.))
 if weks:box=AABB(Vector3(380.,11.96,-116.),Vector3(15.,10.,25.))
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 for i in state.get_node_count():
  var pose=Transform3D.IDENTITY
  var m=null
  for j in state.get_node_property_count(i):
   var key=state.get_node_property_name(i,j)
   if key=="transform":pose=state.get_node_property_value(i,j)
   if key=="mesh":m=state.get_node_property_value(i,j)
  if i>0:pose=poses.get(state.get_node_path(i,true),Transform3D.IDENTITY)*pose
  poses[state.get_node_path(i)]=pose
  if not m or not str(state.get_node_name(i)).begins_with("Survey backdrop"):continue
  if not box.intersects(pose*m.get_aabb()):continue
  var pts=m.get_faces()
  for k in range(0,pts.size(),3):
   var a=pose*pts[k]
   if not box.has_point(a):continue
   var b=pose*pts[k+1]
   var c=pose*pts[k+2]
   if not box.has_point(b) or not box.has_point(c):continue
   var normal=(c-a).cross(b-a).normalized()
   if absf(normal.y)<.02:continue
   var mid=Vector2(a.x+b.x+c.x,a.z+b.z+c.z)/3.
   for id in targets:
    if not Geometry2D.is_point_in_polygon(mid,ring[id]):continue
    var floors={"DC35":12.44,"DC36":15.22,"E091":11.03,"DD16":7.21,"E090":11.59,"E08F":15.16,"E08D":10.63,"DCF7":10.47,"E6DF":9.21}
    var eave=floors[id] if floors.has(id) else preload("res://v660/waska.gd").LOTS[id][4]
    if minf(a.y,minf(b.y,c.y))<eave-.061:continue
    for p in [a,b,c]:
     st.set_normal(normal if normal.y>=0. else -normal)
     st.add_vertex(p)
    counts[id]+=1
    print("TW_ARCH_SLOPE " if arch else ("TW_17_SLOPE " if weks else "TW_WASKA_SLOPE "),id," ",a," ",b," ",c)
    break
 print("TW_ARCH_SLOPES " if arch else ("TW_17_SLOPES " if weks else "TW_WASKA_SLOPES "),JSON.stringify(counts))
 if counts.size()!=targets.size() or 0 in counts.values():return false
 var node=MeshInstance3D.new()
 node.name="Arch_Survey" if arch else ("Weks_Survey" if weks else "Waska_Survey")
 node.mesh=st.commit()
 node.material_override=scene.material("9e9691",.893)
 node.material_override.cull_mode=BaseMaterial3D.CULL_DISABLED
 scene.add_child(node)
 return true

func original22():
 var data=JSON.parse_string(FileAccess.get_file_as_string("res://v660/blocks.json"))
 var ring=PackedVector2Array()
 for row in data:
  if row[0]=="E092":
   for v in row[1]:ring.append(Vector2(v[0],v[1]))
 var state=load("res://world/district.glb").get_state()
 var poses={}
 for i in state.get_node_count():
  var pose=Transform3D.IDENTITY
  var mesh
  for j in state.get_node_property_count(i):
   var key=state.get_node_property_name(i,j)
   if key=="transform":pose=state.get_node_property_value(i,j)
   if key=="mesh":mesh=state.get_node_property_value(i,j)
  if i>0:pose=poses.get(state.get_node_path(i,true),Transform3D.IDENTITY)*pose
  poses[state.get_node_path(i)]=pose
  if mesh==null or state.get_node_name(i)!="Survey backdrop 4 1":continue
  var keys={}
  var counts=[]
  for surface_id in [3,0]:
   var arrays=mesh.surface_get_arrays(surface_id)
   var pts=arrays[Mesh.ARRAY_VERTEX]
   var ids=arrays[Mesh.ARRAY_INDEX]
   if ids==null or ids.is_empty():ids=PackedInt32Array(range(pts.size()))
   var st=SurfaceTool.new()
   st.begin(Mesh.PRIMITIVE_TRIANGLES)
   var count=0
   for k in range(0,ids.size(),3):
    var corners=[]
    for j in 3:
     var p=pose*pts[ids[k+j]]
     var xz=Vector2(p.x,p.z)
     if surface_id==3:
      if p.y<13.2:break
      var inside=Geometry2D.is_point_in_polygon(xz,ring)
      if not inside:
       for n in ring.size():
        if Geometry2D.get_closest_point_to_segment(xz,ring[n-1],ring[n]).distance_to(xz)<.01:
         inside=true
         break
      if not inside:break
     elif not keys.has(Vector3i((p*100.).round())):break
     corners.append(p)
    if corners.size()!=3:continue
    var normal=(corners[2]-corners[0]).cross(corners[1]-corners[0]).normalized()
    if surface_id==3 and normal.y<0.:normal=-normal
    for p in corners:
     st.set_normal(normal)
     st.add_vertex(p)
     if surface_id==3:keys[Vector3i((p*100.).round())]=true
    if surface_id==3:print("TW_22_FACE ",corners)
    count+=1
   counts.append(count)
   if count==0:return false
   var tile=MeshInstance3D.new()
   tile.name="E092_Survey_"+str(surface_id)
   tile.mesh=st.commit()
   tile.material_override=scene.material("9d9490" if surface_id==3 else "e5d6ab",.912)
   scene.add_child(tile)
   if surface_id==3:
    for pt in ring:keys[Vector3i((Vector3(pt.x,2.1041,pt.y)*100.).round())]=true
  print("TW_22_LEGACY ",JSON.stringify([counts,keys.size()]))
  return counts==[22,42] and keys.size()==40
 return false

func check_dac2():
 await get_tree().physics_frame
 await get_tree().physics_frame
 var space=scene.get_world_3d().direct_space_state
 var samples=[]
 for item in scene.entrance_points.get("DAC2",[]):
  var n=item[1]
  var foot=item[0]-Vector3.UP*item[3]*.5
  var gate=n.z>.98
  if not gate and n.x>-.98:continue
  if not gate and absf(foot.z+257.2975)>.01:continue
  for stride in ([.46,.85,1.22,1.42,1.88,2.13] if gate else [.46,.85,1.22]):
   var u=foot+n*stride
   var back=space.intersect_ray(PhysicsRayQueryParameters3D.create(u+Vector3.UP*1.1,foot-n*.24+Vector3.UP*1.1,1))
   var support=space.intersect_ray(PhysicsRayQueryParameters3D.create(u+Vector3.UP*.61,u-Vector3.UP*2.,1))
   if support.is_empty() or back.is_empty():return false
   var height=foot.y-support.position.y
   samples.append([gate,stride,height,back.position.distance_to(foot+Vector3.UP*1.1)])
 print("TW_GOLD_STEPS ",JSON.stringify(samples))
 for row in samples:
  var expected=0. if not row[0] or row[1]<1.26 else (.146 if row[1]<1.58 else .292)
  if absf(row[2]-expected)>.07 or row[3]>.002:return false
 return samples.size()==9

func check_rybna():
 await get_tree().physics_frame
 await get_tree().physics_frame
 var space=scene.get_world_3d().direct_space_state
 var samples=[]
 var ring=[]
 for row in JSON.parse_string(FileAccess.get_file_as_string("res://v660/blocks.json")):
  if row[0]=="DBAB":ring=row[1]
 for spec in [[1,2.308],[1,8.314],[7,1.973],[7,5.083],[7,8.243]]:
  var a=ring[spec[0]-1]
  var b=ring[spec[0]]
  var along=Vector3(b[0]-a[0],0.,b[1]-a[1]).normalized()
  var n=along.cross(Vector3.UP)
  var origin=Vector3(a[0],0.,a[1])+along*spec[1]
  var found=0
  for item in scene.entrance_points["DBAB"]:
   var foot=item[0]-Vector3.UP*item[3]*.5
   if item[1].dot(n)<.999 or (foot*Vector3(1.,0.,1.)).distance_to(origin)>.002:continue
   found+=1
   for stride in [.46,.85,1.22]:
    var p=foot+n*stride
    var back=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*1.1,foot-n*.24+Vector3.UP*1.1,1))
    var ground=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*.61,p-Vector3.UP*1.5,1))
    if back.is_empty() or ground.is_empty():return false
    samples.append([spec[0],spec[1],stride,foot.y-ground.position.y,back.position.distance_to(foot+Vector3.UP*1.1)])
  if found!=1:return false
 print("TW_29_APPROACH ",JSON.stringify(samples))
 return samples.size()==15 and samples.all(func(v):return absf(v[3])<.18 and v[4]<.002)

func check_steps47():
 await get_tree().physics_frame
 await get_tree().physics_frame
 var space=scene.get_world_3d().direct_space_state
 var samples=[]
 for item in scene.entrance_points["E093"]:
  var n=item[1]
  if n.x<.94 or n.z>-.30:continue
  var foot=item[0]-Vector3.UP*item[3]*.5
  var count=3 if foot.z> -168. else 1
  for i in count+1:
   var p=foot+n*(.141+.303*i)
   var support=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*.62,p-Vector3.UP*1.5,1))
   var back=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*1.1,foot-n*.2+Vector3.UP*1.1,1))
   if support.is_empty() or back.is_empty():return false
   samples.append([count,i,foot.y-support.position.y,back.position.distance_to(foot+Vector3.UP*1.1)])
 print("TW_47_STEPS ",JSON.stringify(samples))
 return samples.size()==6 and samples.all(func(v):return absf(v[2]-v[1]*.147)<.032 and v[3]<.002)

# Extract the 49 original surveyed triangles before applying the very
# same elevation correction and frontage replacement as in the city.
func survey_part(id,source,pose,lot,west):
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var count=0
 for i in source.get_surface_count():
  var data=source.surface_get_arrays(i)
  var pts=data[Mesh.ARRAY_VERTEX]
  var ix=data[Mesh.ARRAY_INDEX]
  if ix==null or ix.is_empty():ix=PackedInt32Array(range(pts.size()))
  for j in range(0,ix.size(),3):
   var a=pose*pts[ix[j]]
   if not west.belongs(a):continue
   var b=pose*pts[ix[j+1]]
   var c=pose*pts[ix[j+2]]
   if not west.belongs(b) or not west.belongs(c):
    if group_name=="baylas":continue
    return false
   for p in [a,b,c]:
    st.set_normal((c-a).cross(b-a).normalized())
    st.add_vertex(p)
   count+=1
 if count!=west.PARTS[id]:
  push_error("Lot survey "+str([id,count,west.PARTS[id]]))
  return false
 var node=MeshInstance3D.new()
 node.name=id
 node.mesh=st.commit()
 node.mesh.surface_set_material(0,scene.material("846354" if id.begins_with("roof") else "b49c83",.87))
 lot.add_child(node)
 if id.begins_with("wall"):
  node.create_trimesh_collision()
  node.get_child(0).get_child(0).shape.backface_collision=true
 return true

# Retain the Krakowska import for the two adjacent buildings. Slice
# whole triangles before creating geometry or collision objects.
func shops_source(with_eight):
 var tower=group_name=="baytower"
 var root=Node3D.new()
 root.name="Krakowska"
 surface.add_child(root)
 var state=load("res://world/krakowska.glb").get_state()
 var poses={}
 var seen={}
 var filter=preload("res://v660/regrade_d760.gd")
 for i in state.get_node_count():
  var pose=Transform3D.IDENTITY
  var mesh=null
  for j in state.get_node_property_count(i):
   var field=state.get_node_property_name(i,j)
   if field=="transform":pose=state.get_node_property_value(i,j)
   if field=="mesh":mesh=state.get_node_property_value(i,j)
  if i>0:pose=poses.get(state.get_node_path(i,true),Transform3D.IDENTITY)*pose
  poses[state.get_node_path(i)]=pose
  var id=str(state.get_node_name(i))
  if not mesh:continue
  var east=tower and id in ["metal650_498","render650_498","wall650_498","rooms650_498","oak650_498","lime650_498"]
  if not east and not (with_eight and id in filter.PARTS) and not id in ["roof650_3","wall650_499","wall650_599","render650_499","render650_599",
     "rooms650_499","rooms650_599","oak650_499","oak650_599","lime650_599","lime650_499",
     "metal650_599","metal650_499","brick650_499","m4patina650_3","foliage650_3"]:continue
  var clone=ArrayMesh.new()
  var count=0
  for j in mesh.get_surface_count():
   var arrays=mesh.surface_get_arrays(j)
   var verts=arrays[Mesh.ARRAY_VERTEX]
   var indices=arrays[Mesh.ARRAY_INDEX]
   if indices==null or indices.is_empty():indices=PackedInt32Array(range(verts.size()))
   var ok=PackedByteArray()
   ok.resize(verts.size())
   for v in verts.size():
    var p=pose*verts[v]
    if id in filter.PARTS and filter.belongs(p):
     if with_eight:ok[v]=1
     continue
    if tower and p.x>= -208. and p.x< -171.6 and p.z>62. and p.z<102.55:
     if id=="foliage650_3" and p.z>85.:continue
     ok[v]=1
     continue
    if p.x< -222.12 or p.x> -186.36 or p.z>79. or p.z<48.:continue
    if p.z<50.93+.4*(p.x+221.94)-2.4:continue
    if p.x< -222.+.226*(p.z-50.93)-.65:continue
    if p.z>73. and p.x< -205.:continue
    ok[v]=1
   var keep=PackedInt32Array()
   for k in range(0,indices.size(),3):
    if ok[indices[k]] and ok[indices[k+1]] and ok[indices[k+2]]:
     for l in 3:keep.append(indices[k+l])
   if not keep:continue
   arrays[Mesh.ARRAY_INDEX]=keep
   clone.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
   clone.surface_set_material(clone.get_surface_count()-1,mesh.surface_get_material(j))
   count+=keep.size()/3
  if not count:continue
  var node=MeshInstance3D.new()
  node.name=id
  node.transform=pose
  node.mesh=clone
  root.add_child(node)
  if id.begins_with("wall") or id.begins_with("lime") or id.begins_with("brick") or id.begins_with("m4patina"):
   node.create_trimesh_collision()
   node.get_child(0).get_child(0).shape.backface_collision=true
  seen[id]=count
 # Match the pigment, photographic materials and room lookup selected
 # by citylife/atmosphere.gd without loading other districts or actors.
 preload("res://citylife/pigment.gd").apply(root)
 var profile=preload("res://citylife/photo/profile.gd").new()
 var env=Environment.new()
 var solar=DirectionalLight3D.new()
 var sky=ProceduralSkyMaterial.new()
 env.sky=Sky.new()
 env.sky.sky_material=sky
 profile.prepare(env,solar,sky)
 var glass=ShaderMaterial.new()
 glass.shader=preload("res://citylife/interior.gdshader")
 glass.set_shader_parameter("rooms",preload("res://citylife/assets/lookup651.png"))
 glass.set_shader_parameter("palette",preload("res://citylife/assets/palette651.png"))
 glass.set_shader_parameter("furnishings",preload("res://citylife/assets/furnish650.png"))
 glass.set_shader_parameter("square_view",preload("res://k63/sobieski_detail.gd").new().texture("square_view.rgba",2048,1024,Image.FORMAT_RGBA8))
 for child in root.get_children():
  for i in child.mesh.get_surface_count():
   var mat=child.get_active_material(i)
   profile.register(child,i,mat,mat.resource_name.to_lower())
  if str(child.name).begins_with("rooms"):
   child.material_override=glass
   child.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 profile.refresh_materials()
 print("TW_MOS finishes ",profile.enabled," ",profile.records.size())
 solar.free()
 print("TW_MOS shops ",JSON.stringify(seen))
 if seen.size()!=(22 if tower else (18 if with_eight else 16)):return false
 if with_eight:
  preload("res://v660/courtyards.gd").build(scene,"D760")
  if not scene.has_node("MOS_D760"):return false
 preload("res://v660/shop_letters.gd").new().streets(scene,true)
 if not scene.has_node("Moscickiego_6_E0D4"):return false
 if not scene.has_node("Moscickiego_4_E4BF"):return false
 if tower:
  var tower13=preload("res://v660/moscickiego/tower.gd").new()
  if not tower13.build(scene):return false
  await get_tree().physics_frame
  await get_tree().physics_frame
  var space=scene.get_world_3d().direct_space_state
  for n in 4:
   tower13.plane(tower13.EDGE[n],tower13.EDGE[n+1])
   for x in [[1.95,4.6,5.35,9.45,13.15,16.65],[.27,1.46,2.77],[2.58,6.92,11.33],[2.7,5.6,7.14]][n]:
    var samples=[]
    for offset in [.18,.47,.86,1.23]:
     var pt=tower13.pt(x,-3.,offset)
     var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(pt,pt-Vector3.UP*6.,1))
     samples.append([snappedf(hit.position.y,.001),str(hit.collider.name)] if hit else [])
    print("TW_TOWER floor ",n," ",x," ",JSON.stringify(samples))
  if not tower13.check13(scene):return false
  if not await check_steps_four(tower13,true):return false
 if group_name in ["bay4","bay468"] and not await check_steps_four():return false
 if with_eight:
  await get_tree().physics_frame
  await get_tree().physics_frame
  if not preload("res://v660/moscickiego/eight.gd").new().check(scene):return false
  if not await check_steps_eight():return false
 return true


class LasSurvey:
 const PARTS={"roof650_3":25,"wall650_599":3,"wall650_600":40}
 const LOT=preload("res://v660/moscickiego/lasuch.gd").LOT
 static func belongs(p):
  if preload("res://v660/sowinskiego.gd").belongs(p):return true
  if p.x< -229. or p.x> -214. or p.z<9. or p.z>27.:return false
  for v in LOT:
   if v.distance_squared_to(p)<.000009:return true
  return false

func eight_sources(corner=false):
 var survey=(LasSurvey if group_name=="baylas" else preload("res://v660/sowinskiego.gd")) if corner else preload("res://v660/regrade_d760.gd")
 var lot=Node3D.new()
 lot.name="Krakowska"
 surface.add_child(lot)
 var state=load("res://world/krakowska.glb").get_state()
 var poses={}
 for i in state.get_node_count():
  var pose=Transform3D.IDENTITY
  var mesh=null
  for j in state.get_node_property_count(i):
   var field=state.get_node_property_name(i,j)
   if field=="transform":pose=state.get_node_property_value(i,j)
   if field=="mesh":mesh=state.get_node_property_value(i,j)
  if i>0:pose=poses.get(state.get_node_path(i,true),Transform3D.IDENTITY)*pose
  poses[state.get_node_path(i)]=pose
  var id=str(state.get_node_name(i))
  if id in survey.PARTS and not survey_part(id,mesh,pose,lot,survey):return false
 if corner:
  if lot.get_child_count()!=3:return false
  if group_name=="baylas":preload("res://v660/courtyards.gd").build(scene,"D7D3")
  preload("res://v660/courtyards.gd").build(scene,"D7D4")
  var model=preload("res://v660/sowinskiego.gd").new()
  model.streets(scene)
  preload("res://v660/moscickiego/street.gd").furniture(scene,group_name)
  if not scene.has_node("Sowinskiego_2_D7D4"):return false
  scene.get_node("Lot_survey25").name="Lot_D7D4"
  for side in [[-230.11,36.28,-214.19,42.62],[-214.19,42.62,-211.,40.04],[-211.,40.04,-214.47,24.78]]:
   model.plane(Vector2(side[0],side[1]),Vector2(side[2],side[3]))
   var samples=[]
   for k in 10:
    var p=model.pt(k*model.L/9.,0.,.44)
    var ray=PhysicsRayQueryParameters3D.create(p,p-Vector3.UP*10.,1)
    var hit=scene.get_world_3d().direct_space_state.intersect_ray(ray)
    samples.append([snappedf(model.level(k*model.L/9.,.44),.001),snappedf(hit.position.y,.001) if hit else null,str(hit.collider.name) if hit else ""])
   print("TW_MOS D7D4 strip ",JSON.stringify(samples))
  await get_tree().physics_frame
  await get_tree().physics_frame
  if group_name=="baylas" and not preload("res://v660/moscickiego/lasuch.gd").new().check4(scene):return false
  if group_name=="baylas":
   parked_row=shop_walker()
   parked_row.player.global_position=Vector3(0.,-50.,0.)
   for pos in preload("res://v660/start.gd").PARK:
    if pos[2]<12. or pos[2]>33. or pos[0]< -216. or pos[0]> -206.:continue
    var car=parked_row._spawn(pos[4])
    car.global_position=Vector3(pos[0],pos[1],pos[2])
    car.rotation.y=pos[3]
    parked_row.cars.append(car)
   await get_tree().physics_frame
   parked_row._ground_fleet()
   await get_tree().physics_frame
   if not preload("res://v660/moscickiego/parking.gd").fleet(parked_row):return false
   if not await drive_sow(parked_row):return false
  if not preload("res://v660/moscickiego/parking.gd").new().check(scene):return false
  if not model.check_corner(scene):return false
  return await check_steps_four(model)
 if lot.get_child_count()!=4:return false
 preload("res://v660/courtyards.gd").build(scene,"D760")
 if not scene.has_node("MOS_D760"):return false
 scene.get_node("Lot_survey25").name="Lot_D760"
 await get_tree().physics_frame
 await get_tree().physics_frame
 if not preload("res://v660/moscickiego/eight.gd").new().check(scene):return false
 return await check_steps_eight()

class ShopWalker extends CharacterBody3D:
 var rig=Node3D.new()

func shop_walker():
 var controller=preload("res://v660/mobility.gd").new()
 var walker=ShopWalker.new()
 var collider=CollisionShape3D.new()
 var capsule=CapsuleShape3D.new()
 capsule.radius=.31
 capsule.height=1.79
 collider.shape=capsule
 collider.position.y=.895
 walker.add_child(collider)
 walker.add_child(walker.rig)
 walker.floor_snap_length=.18
 controller.player=walker
 controller.board=CharacterBody3D.new()
 controller.add_child(controller.board)
 controller.add_child(walker)
 scene.add_child(controller)
 return controller

func drive_sow(ride):
 # Northbound pass between the occupied row and both lamp columns.
 # Command 6 m/s on the tangent, preserve the normal collision and
 # suspension step. No repositioning once the van starts moving.
 var van=ride._spawn(7)
 ride.mode=ride.CAR
 ride.car_model=7
 ride.body=van
 ride.player.collision_layer=0
 ride.player.collision_mask=0
 ride.snow=true
 ride.drive_yaw=.216
 van.rotation.y=ride.drive_yaw
 van.global_position=Vector3(-203.414,-5.62,39.46)
 await get_tree().physics_frame
 ride._fit(van,ride._wheels(van),0.,true)
 var max_roll=0.
 var tires=0
 for k in 290:
  await get_tree().physics_frame
  ride.speed=6.
  ride._step(1./60.)
  var contact=ride._wheels(van)
  max_roll=maxf(max_roll,absf(contact.camber))
  if contact.n!=4 or contact.kerb or ride.collisions or ride.recoveries or not ride.grounded or ride.surface!="asfalt":
   push_error("Sow drive "+str([k,van.global_position,ride.collisions,ride.last_hit,ride.surface,contact]))
   return false
  tires+=contact.n
 print("TW_MOS van ",tires," ",ride.travel," ",ride.collisions," ",ride.recoveries," ",max_roll)
 var ok=absf(ride.travel-29.)<.012 and max_roll<.081
 ride.player.global_position=Vector3(0.,-50.,0.)
 ride.body=null
 ride.snow=false
 ride.mode=ride.WALK
 van.queue_free()
 await get_tree().physics_frame
 return ok

func check_steps_four(corner=null,tower=false):
 var controller=shop_walker()
 var walker=controller.player
 var facade=corner if corner else preload("res://v660/moscickiego/four.gd").new()
 var label="tower" if tower else ("sow" if corner else "four")
 var doors=[]
 if tower:
  for entry in corner.DOORS:doors.append([entry[1],entry[2],entry[3],entry[0]])
 else:doors=[[3.05,corner.SILL_M,-.17,0],[10.25,corner.SILL_S,-.17,2]] if corner else [[2.363,-5.45,-.236],[9.04,-5.565,-.153]]
 if corner and not tower:doors.append([0.,-6.00768,0.,3])
 if group_name=="baylas":
  doors.append([4.95,-6.486,-.232,4])
  doors.append([0.,-5.35018,0.,5])
 var passed={}
 for target in doors:
  if group_name=="baylas":label="las" if target[3]>=4 else "sow"
  if group_name=="baylas" and target[3]==4:
   facade.plane(Vector2(-214.47,24.78),Vector2(-217.61,9.73))
  elif group_name=="baylas" and target[3]==5:
   var rear=Vector2(-227.38,14.4825)
   facade.plane(rear,rear+Vector2(-.974555,.224148))
  elif tower:facade.plane(corner.EDGE[target[3]],corner.EDGE[target[3]+1])
  elif corner and target[3]==3:
   var rear=Vector2(-227.31749,31.1625)
   facade.plane(rear,rear+Vector2(-.9285846,-.3711208))
  elif corner:facade.plane(corner.CORNER[target[3]],corner.CORNER[target[3]+1])
  else:facade.align4()
  walker.rig.basis=facade.f.basis
  for offset in [-.19,0.,.19]:
   var x=target[0]+offset
   walker.global_position=facade.pt(x,target[1]-.041,1.135)
   var rises=0
   Input.action_press("forward")
   for i in 41:
    await get_tree().physics_frame
    walker.velocity=facade.f.basis.z*(-2.55 if i>5 else 0.)-Vector3.UP*.52
    walker.move_and_slide()
    controller._walk_step(1./60.)
    if absf(walker.global_position.y-target[1])<.009:rises+=1
   Input.action_release("forward")
   var p=facade.f.affine_inverse()*walker.global_position
   print("TW_MOS ",label," approach ",x," ",p," ",rises)
   if absf(p.x-x)<.06 and absf(p.y-target[1])<.012 and absf(p.z-target[2]-.31)<.022 and rises>=3:
    passed[label]=passed.get(label,0)+1
 controller.queue_free()
 var total=0
 for key in passed:
  print("TW_MOS ",key," entries ",passed[key])
  total+=passed[key]
 return total==doors.size()*3

func check_steps_eight():
 var controller=shop_walker()
 var walker=controller.player
 var facade=preload("res://v660/moscickiego/eight.gd").new()
 facade.plane(-221.94,50.93,-249.37,40.14)
 walker.rig.basis=facade.rot
 var passed=0
 for x in [2.41,2.6,2.79]:
  walker.global_position=facade.pt(x,-6.14,1.12)
  var first=0
  var second=0
  Input.action_press("forward")
  for i in 45:
   await get_tree().physics_frame
   walker.velocity=facade.normal*(-2.55 if i>5 else 0.)-Vector3.UP*.52
   walker.move_and_slide()
   controller._walk_step(1./60.)
   var h=walker.global_position.y
   if h> -6.08 and h< -5.97:first+=1
   if h> -5.9:second+=1
  Input.action_release("forward")
  var p=facade.rot.inverse()*(walker.global_position-facade.start)
  print("TW_MOS eight approach ",x," ",p," ",first," ",second)
  if absf(p.x-x)<.06 and absf(p.y+5.86)<.015 and absf(p.z+.229)<.04 and first>0 and second>0:passed+=1
 controller.queue_free()
 print("TW_MOS eight entries ",passed)
 return passed==3


func rear_support():
 # At the back of the health centre the local DEM has a cutout for
 # Krakowska. Keep only the original triangle under all three probes.
 var state=load("res://world/krakowska.glb").get_state()
 var poses={}
 for i in state.get_node_count():
  var pose=Transform3D.IDENTITY
  var mesh=null
  for j in state.get_node_property_count(i):
   var field=state.get_node_property_name(i,j)
   if field=="transform":pose=state.get_node_property_value(i,j)
   if field=="mesh":mesh=state.get_node_property_value(i,j)
  if i>0:pose=poses.get(state.get_node_path(i,true),Transform3D.IDENTITY)*pose
  poses[state.get_node_path(i)]=pose
  if str(state.get_node_name(i))!="sidewalk650_4" or not mesh:continue
  var faces=mesh.get_faces()
  for k in range(0,faces.size(),3):
   var a=pose*faces[k]
   if a.distance_to(Vector3(-272.1581,-7.397316,70.50319))>.002:continue
   var b=pose*faces[k+1]
   var c=pose*faces[k+2]
   if b.distance_to(Vector3(-279.9963,-7.535635,80.34239))>.002:continue
   if c.distance_to(Vector3(-276.9749,-7.482317,71.29815))>.002:continue
   var body=StaticBody3D.new()
   var shape=CollisionShape3D.new()
   body.name="sidewalk650_4"
   shape.shape=ConcavePolygonShape3D.new()
   shape.shape.set_faces(PackedVector3Array([a,b,c]))
   body.add_child(shape)
   scene.add_child(body)
   return true
 return false

func bay_sources():
 var state=load("res://world/krakowska.glb").get_state()
 var poses={}
 var root=Node3D.new()
 root.name="Lot_survey25"
 scene.add_child(root)
 for i in state.get_node_count():
  var pose=Transform3D.IDENTITY
  var mesh=null
  for j in state.get_node_property_count(i):
   var field=state.get_node_property_name(i,j)
   if field=="transform":pose=state.get_node_property_value(i,j)
   if field=="mesh":mesh=state.get_node_property_value(i,j)
  if i>0:pose=poses.get(state.get_node_path(i,true),Transform3D.IDENTITY)*pose
  poses[state.get_node_path(i)]=pose
  var id=str(state.get_node_name(i))
  var ground=group_name in ["baytower","baylas"] and id in ["ground650650_2","ground650650_3"]
  if not mesh or not ground and not id in ["kerb650_3","sidewalk650_3","sidewalk650_4","asphalt650_3","asphalt650_4"]:continue
  var node=MeshInstance3D.new()
  node.name=id
  node.mesh=mesh
  node.transform=pose
  root.add_child(node)
  node.create_trimesh_collision()
  node.get_child(0).name=id+"_col"
  node.get_child(0).get_child(0).name="CollisionShape3D"
 if root.get_child_count()!=(7 if group_name in ["baytower","baylas"] else 5) or not preload("res://v660/moscickiego/bay.gd").build(scene,root):return false
 await get_tree().physics_frame
 await get_tree().physics_frame
 var space=scene.get_world_3d().direct_space_state
 var park=preload("res://v660/start.gd").PARK[10]
 var car=preload("res://v660/models.gd").car(park[4])
 root.add_child(car)
 car.position=Vector3(park[0],park[1],park[2])
 car.rotation.y=park[3]
 var wheels=[]
 for i in 4:
  var p=car.get_node("Axle"+str(i)).global_position
  var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP,p-Vector3.UP))
  if not hit or hit.collider.name!="MOS_Asphalt25":return false
  wheels.append(hit.position.y)
 car.position.y=(wheels[0]+wheels[1]+wheels[2]+wheels[3])*.25
 car.rotation.x=atan2(wheels[0]-wheels[2],2.49)
 car.rotation.z=atan2(wheels[1]-wheels[0],1.456)
 if absf(car.rotation.z)>.03:return false
 var axis=Vector3(-52.404,0.,-19.618).normalized()
 var south=Vector3(axis.z,0.,-axis.x)
 var checked=0
 var max_step=0.
 for i in 161:
  var center=Vector3(-203.594,0.,51.483)+axis*(5.5+i*.25)
  var last_y=0.
  for t in [2.28,3.04,3.83,4.76]:
   var p=center+south*t
   var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(p-Vector3.UP*4.,p-Vector3.UP*9.))
   if not hit or (t<4. and hit.collider.name!="MOS_Asphalt25") or (t>4. and not str(hit.collider.name).begins_with("sidewalk")):
    push_error("Sowinskiego cross section "+str([i,t,hit]))
    return false
   if t>4.:max_step=maxf(max_step,hit.position.y-last_y)
   last_y=hit.position.y
   checked+=1
 if max_step>.19:
  push_error("Sowinskiego kerb height "+str(max_step))
  return false
 var query=PhysicsShapeQueryParameters3D.new()
 var capsule=CapsuleShape3D.new()
 capsule.radius=.38
 capsule.height=1.76
 query.shape=capsule
 var walks=0
 for i in 181:
  var center=Vector3(-203.594,0.,51.483)+axis*(5.5+i*.25)+south*4.76
  var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(center-Vector3.UP*4.,center-Vector3.UP*9.))
  if not hit or not str(hit.collider.name).begins_with("sidewalk"):return false
  query.transform=Transform3D(Basis.IDENTITY,hit.position+Vector3.UP*.97)
  for sign0 in [-1.,1.]:
   query.motion=axis*.25*sign0
   if space.intersect_shape(query,1) or space.cast_motion(query)[0]<.999:return false
   walks+=1
 var seams=0
 for edge in [[-204.8659,-5.9155,54.4767,-204.0745,-5.89931,55.9707],
    [-257.5345,-7.22790,35.5777,-257.2248,-7.2178,34.8711],
    [-257.2248,-7.2178,34.8711,-256.1027,-7.1929,31.8743],
    [-254.9565,-7.1674,28.8865,-207.1474,-5.9523,46.7885],
    [-190.11859,-5.628463,60.75153,-204.8659,-5.915464,54.47672],
    [-184.3763,-5.513875,63.08395,-190.11859,-5.628463,60.75153],
    [-187.30855,-5.520501,63.91195,-204.0745,-5.852791,55.97071],
    [-207.1474,-5.9523,46.7885,-207.3247,-5.9552,43.6269],
    [-200.7679,-5.8505,46.2435,-200.5943,-5.8478,49.339],
    [-200.5943,-5.8478,49.339,-187.6613,-5.5776,54.8418],
    [-187.6613,-5.5776,54.8418,-182.6083,-5.4816,56.8943]]:
  var a=Vector3(edge[0],edge[1],edge[2])
  var b=Vector3(edge[3],edge[4],edge[5])
  var normal=a.direction_to(b).cross(Vector3.UP)
  for i in 32:
   var p=a.lerp(b,(i+.5)/32.)+Vector3.UP*.025
   var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+normal*.008,p-normal*.008))
   if not hit or hit.collider.name!="MOS_Asphalt25" or hit.position.distance_to(p)>.003:
    push_error("Sowinskiego open kerb "+str([p,hit]))
    return false
   seams+=1
 print("TW_MOS bay edges ",seams," ",walks)
 print("TW_MOS bay supports ",checked," ",JSON.stringify(wheels)," ",car.rotation.z," ",max_step)
 # The GLB has no seasonal materials in isolation. Give the
 # retained geometry the district walk finish for this daylight view.
 for mesh in root.get_children():
  if not mesh is MeshInstance3D:continue
  if str(mesh.name).begins_with("kerb"):
   mesh.material_override=scene.material("9f9e99",.83)
   continue
  var clone=ArrayMesh.new()
  for i in mesh.mesh.get_surface_count():
   var arr=mesh.mesh.surface_get_arrays(i)
   var uv=PackedVector2Array()
   uv.resize(arr[Mesh.ARRAY_VERTEX].size())
   uv.fill(Vector2(.8 if str(mesh.name).begins_with("asphalt") else -1.,1.))
   arr[Mesh.ARRAY_TEX_UV]=uv
   clone.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
  mesh.mesh=clone
  mesh.material_override=scene.mat
 preload("res://v660/models.gd").parked(car,false)
 return true

func terrain_and_finishes(d):
 var file=FileAccess.open("res://v660/terrain.bin",FileAccess.READ)
 var dims=file.get_buffer(16).to_int32_array()
 d.X=dims[0]
 d.Z=dims[1]
 d.W=dims[2]
 d.H=dims[3]
 d.data=file.get_buffer(file.get_length()-16).to_float32_array()
 var image=Image.create_from_data(512,512,false,Image.FORMAT_RGBA8,FileAccess.get_file_as_bytes("res://k63/powder.rgba"))
 image.generate_mipmaps()
 var powder=ImageTexture.create_from_image(image)
 d.a={"detail":{"fields":{"powder":powder}}}
 d.mat.shader=preload("res://v660/paving.gdshader")
 d.mat.set_shader_parameter("stone",preload("res://world/district_setts.jpg"))
 d.mat.set_shader_parameter("slabs",preload("res://world/district_walk41.jpg"))
 d.mat.set_shader_parameter("powder",powder)
 var saved={}
 if "E7C8" in SCOPES[group_name][0] or group_name=="heritage":
  # The bank cut is outside the preview. Require the court to remain
  # disjoint from all existing surveyed threshold corrections.
  for name in ["threshold_grades","tarnovia_bank"]:
   var records=JSON.parse_string(FileAccess.get_file_as_string("res://v660/"+name+".json"))
   for rows in (records.values() if records is Dictionary else [records]):
    for item in rows:
     if Rect2(310.,-198.,41.,32.).has_point(Vector2(item[0],item[1])):
      push_error("Court overlaps a threshold")
      get_tree().quit(2)
      return
  preload("res://v660/bima.gd").landing(d,saved)
 var center=SCOPES[group_name][1]
 var half=144 if group_name=="mosfork" else 48 if SCOPES[group_name][0].size()>1 or group_name in ["twL02","heritage"] else 24
 if group_name=="baytower":
  for x in [624,672,720]:
   for z in [480,528]:d.terrain(x,z)
 elif group_name in ["baylas","baysow"]:
  preload("res://v660/moscickiego/terrain.gd").sowinskiego(d)
  # Match production paving tiles at the corner, including both seams.
  for x in [624,672]:
   for z in [432,480]:d.terrain(x,z)
 elif group_name.begins_with("mos"):
  var terrain=preload("res://v660/moscickiego/terrain.gd")
  terrain.connect_grid(d,center[0]-half<d.X)
  terrain.local(d,Vector2(center[0],center[1]),half)
 else:
  for x in range(int(center[0])-d.X-half,int(center[0])-d.X+half,48):
   for z in range(int(center[1])-d.Z-half,int(center[1])-d.Z+half,48):d.terrain(x,z)
 for idx in saved:d.data[idx]=saved[idx]
 for warm in [false,true]:
  var pane=ShaderMaterial.new()
  pane.shader=preload("res://v660/panes.gdshader")
  pane.set_shader_parameter("powder",powder)
  pane.set_shader_parameter("warm",warm)
  d.panes.append(pane)
 d.glass=d.material("344858",.23,.29)
 d.lit=d.material("c19867",.29,.17)
 d.trim=d.material("d6c9b2",.84)
 d.plaster=d.material("ffffff",.83)
 d.plaster.normal_enabled=true
 d.plaster.normal_texture=preload("res://world/market_market60_mineral_normal.png")
 d.plaster.normal_scale=.25
 d.plaster.uv1_triplanar=true
 d.plaster.uv1_scale=Vector3.ONE*.55
 d.tile=d.material("714739",.78)
 d.metal=d.material("303c43",.49,.47)

func corner(d,row):
 var ring=PackedVector2Array()
 var grades=[]
 for p in row[1]:
  ring.append(Vector2(p[0],p[1]))
  grades.append(d.height(p[0],p[1]))
 grades.sort()
 row[2]=grades[grades.size()/2]
 d.block(row)
 preload("res://v660/lwowska_corner_roof.gd").new().build(d,ring,row[2]+row[3],row[4]-row[3],d.roof_material("a04832"))
 var street=preload("res://v660/lwowska.gd").new()
 street.d=d
 street.rng.seed=1878
 street.address=2
 street.ground=row[2]
 street.eave_y=row[2]+row[3]
 street.m.group="Lwowska_twL02"
 street.grades[street.m.group]=street.ground
 street.plane(ring[6],ring[5])
 street.corner_house()
 street.install_fronts()

func capture():
 var sky=Environment.new()
 sky.background_mode=Environment.BG_COLOR
 sky.background_color=Color("acc6de")
 sky.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 sky.ambient_light_color=Color("d4e4ff")
 sky.ambient_light_energy=.57
 sky.tonemap_mode=Environment.TONE_MAPPER_FILMIC
 surface.world_3d.environment=sky
 var sun=DirectionalLight3D.new()
 sun.light_color=Color("ffead5")
 sun.light_energy=1.09
 sun.shadow_enabled=true
 sun.directional_shadow_max_distance=94.
 surface.add_child(sun)
 if group_name=="baytower":sun.look_at(Vector3(-.84,-1.,.165))
 elif group_name in ["baylas","baysow"]:sun.look_at(Vector3(-.57,-1.,-.85))
 elif group_name in ["mos2a","mosstar"]:
  sun.look_at(Vector3(-.8,-1.,-.24))
 else:sun.look_at(Vector3(-.29,-1.,-.63) if group_name in ["mos13","mosbend","mos15","mosrow"] else Vector3(.85,-1.,.51))
 var c=Camera3D.new()
 c.near=.066
 c.far=1400.
 surface.add_child(c)
 c.make_current()
 var panel=TextureRect.new()
 panel.texture=surface.get_texture()
 panel.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
 add_child(panel)
 panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 for v in views:
  if parked_row:
   parked_row.visible=v[0].begins_with("park-")
   for car in parked_row.cars:
    preload("res://v660/models.gd").parked(car.get_child(0),v[0]=="park-snow")
  if v[0] in ["las-front","sow-front"]:
   for canopy in scene.canopies:canopy.show()
  if v[0] in ["las-front","tower-front","sow-front","E0CF-base","fork-south","bay-front","eight-front","six-front","pair-road","four-front","strip-overview"] or v[0] in ["16-front","16-opposite","2a-front"]:
   scene.mat.set_shader_parameter("winter",false)
   for roof in scene.roof_materials:roof.set_shader_parameter("winter",false)
  if v[0]=="E092-summer":
   for canopy in scene.canopies:canopy.show()
   scene.mat.set_shader_parameter("winter",false)
  c.position=Vector3(v[1],v[2],v[3])
  c.look_at(Vector3(v[4],v[5],v[6]))
  c.fov=v[7]
  c.reset_physics_interpolation()
  surface.render_target_update_mode=SubViewport.UPDATE_ONCE
  await RenderingServer.frame_post_draw
  var img=surface.get_texture().get_image()
  if not img or img.save_jpg(folder.path_join(v[0]+".jpg"),.95)!=OK:
   get_tree().quit(2)
   return
  print("TW_SPOT shot ",v[0]," ",Time.get_ticks_msec())
 print("TW_SPOT preview only ",views.size())
 get_tree().quit(0)
