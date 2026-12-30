# Wielkie Schody, D945 and D892

[Procedura nadrzędna QA](../README.md). Testuj najmniejszy potrzebny fragment. Najpierw testy bez okna, potem lokalny podgląd detalu. Pełne miasto tylko do uzasadnionej integracji i odbioru. GPU wyłącznie przez qa/engine660.py --mode preview na dodatkowym prawym ekranie. Nigdy interactive. Jeden przebieg naraz. Poniższe polecenia stosuj tylko w zgodnym trybie.

From TW660, when no other test is using qa/frontage/bin, run the following
command, optionally followed by the expected production SHA-256.

    python -B game/qa/grand/run.py

The launcher replaces the shared disposable QA PCK. Keep the sources
unchanged during the build. There is no copy of the source tree. Results
are in qa/grand/<attempt>. Exit code zero means the measurement completed.
It does not certify the buildings or their accessibility.

## Reference and outputs

D945_1 through D945_3 run from left to right as seen in the W detail view.
D892 denotes the middle opening only. Local x increases uphill, depth is
measured outwards from the survey edge. X and Z in levels.csv are world
coordinates. All lengths are metres.

* contacts.jsonl holds first contacts per body, measured layer heights and
  normal gameplay traces. The highest mesh point comes from upward surfaces
  in OldTownEast. The flight label uses box orientation parallel to the
  flight treads. Other parallel boxes can share this label. Legacy meshes
  outside OldTownEast are excluded from mesh measurements but still
  participate in the first physical contacts.
* levels.csv gives five lateral positions at ten depths for each opening.
  Door Y is the measured lower edge of the rectangular door panel. The
  panel width and front depth are 1.212 and .232 at D945, 1.327 and .5185
  at D892. A missing datum stays blank. W_foot is the source reference
  for W, never substituted for missing panel geometry. A positive
  mesh_minus_door means the sampled surface is above that edge.
* summary.json includes the cross-section at .60 m depth. Each row gives
  local x, mesh minus panel base, collision minus panel base. Review the
  individual layers around joints. A small vertical discrepancy alone
  does not establish a flat, supported or accessible landing.
* Walks start at depth 2.62 m on the centre line and at lateral offsets of
  16 cm. The original Walker receives forward input for 120 physics ticks,
  then settles for 24 ticks. No jumps, scripted velocity or repositioning
  occur after placement. The current grand.v2 format logs the initial position,
  each of the 120 driven ticks and all 24 subsequent ticks. It also
  records the global physics counter, input state and all contacts in
  each slide collision. Active capsule dimensions, scale, orientation and
  centre offsets are measured before and after each trial. The capsule
  radius used to check clearance is measured from that trial.

## Offline evaluation

    python -B game/qa/grand/assess.py qa/grand/<attempt> --save

An optional --sha256 argument pins the expected production PCK hash.
The evaluator recognises both unversioned historical probes by their
SHA-256 hashes in the attempt manifest. Only those probes may use the
old sequence, every eighth tick through 128 plus ticks 132 through 144.
The historical radius of 0.310 m is flagged as assumed. All other runs
require grand.v2 and stride 1 on every bay, all 145 ordered samples per
trial with consecutive engine counters, and active capsule observations.
Missing frames never select the legacy mode. The same geometry, approach,
support and slide contact requirements apply in both formats. A closure
ray or near-wall position alone does not establish a slide contact.
The technical result is separate from acceptance of the buildings.
