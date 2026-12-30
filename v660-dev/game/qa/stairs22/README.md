# Rynek 22, both entrances

[Procedura nadrzędna QA](../README.md). Testuj najmniejszy potrzebny fragment. Najpierw testy bez okna, potem lokalny podgląd detalu. Pełne miasto tylko do uzasadnionej integracji i odbioru. GPU wyłącznie przez qa/engine660.py --mode preview na dodatkowym prawym ekranie. Nigdy interactive. Jeden przebieg naraz. Poniższe polecenia stosuj tylko w zgodnym trybie.

Run from the TW660 project root with exclusive access to the disposable
qa/frontage/bin directory. The script replaces that directory's test PCK.
It uses one PCK at a time and runs only in headless mode.

    python -B game/qa/stairs22/run.py

Optionally supply the expected production SHA-256 as the first argument.
The script checks it before replacing the QA entry point. The probe leaves
gameplay files intact. Inspect qa/stairs22/<attempt>/assessment.json,
scene.json, walk.jsonl, right_scene.json, right_walk.jsonl and manifest.json. To assess existing data offline
without starting Godot, use the following command with the actual run ID.

    python -B game/qa/stairs22/assess.py qa/stairs22/<attempt>

## Western entrance

The local origin is the centre of the western doorway at the surveyed
facade elevation. Local +Z points into the square. Level 0 is the landing
and level 5 is the first tread encountered from the sidewalk.

* Each of six levels gets nine vertical rays against both the visible
  elevation mesh and the first actual collider seen by the player. These
  samples check the tread interiors. The projecting stone nosings are
  outside the sampled strip.
* At six post stations on each side, horizontal rays check the mesh and
  collision proxies. A separate lateral sweep uses the real capsule with
  the feet raised 19 cm solely to isolate the guard from adjacent steps.
  The midpoint of every top bar, including both horizontal returns, is
  tested separately. These samples do not certify every railing gap.
* Three forward trials start 3.55 m from the frontage, in the centre and
  25 cm to either side. Each trial uses restart_at only for placement
  above the sidewalk. The player settles for 32 physics ticks, walks
  forward for 180 ticks and coasts for 24 ticks. No jump, repositioning,
  collision edits or manually applied velocity occur during the walk.
  Arrival requires grounded support on the landing while forward is held
  and throughout the final 12 ticks. The door remains closed.
* The checks cover straight ascent at the production physics tick rate.
  They do not establish safe descent, diagonal access, interior access,
  visual appearance, or motion on a different character controller.

Failed checks produce a nonzero exit status. Inspect the trace and the
per-lane last contact before attributing a failed ascent to any single
collider. A missing mesh, engine error or incomplete export also fails.

## Right entrance

This frame starts at 90% of the facade length, with the same yaw and
vertical reference. Nine vertical rays per level distinguish the stone
cap from its supporting block. Their expected offset is 7 mm. Horizontal
rays at 0.16 and 0.03 m check both front risers. The two steps have no
stable node names, so their identities are measured before the approaches.

The same three lanes and control sequence are repeated independently on
this side. Each trial must contact the lower then upper block, arrive
while walking, touch the closed door and end grounded on the upper block
for the final 12 ticks. The expected local stop is Z = 0.4 m plus the
actual capsule radius, with 25 mm tolerance. The probe records both
first contact ticks in top, bottom order. See assessment.json under
right.attempts and the three additional right_* checks. Both sets of
checks are required. Historical left-only captures lack the right files.
