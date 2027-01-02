# THE HUMAN VARIABLE

## Permanent contract · after 010

[AGENTS.md](../AGENTS.md) governs every session. The [story bible](STORY.md) owns canon, chronology, opposition and finale. [Architecture](ARCHITECTURE.md), [art direction](ART_DIRECTION.md), [cast](010-CONTINUITY.md), [audio](AUDIO.md), [verification](TESTING.md) and [release controls](DEPLOYMENT.md) are binding within their domains. Read [handoff](PRODUCTION_HANDOFF.md), [decisions](DECISIONS.md) and [roadmap](ROADMAP.md) for actual state. Preserve compatible technical and security requirements and all §12 invariants below. Historical deadlines, tasks, plot alternatives, control schemes and publication permissions cannot override this contract.

**Observe → Understand → Manipulate → Inhabit → Experience consequences → Adapt → Reveal.** In this original cinematic third-person psychological sandbox thriller the world is the interface. The historical film plays uninterrupted with optional skip and replay. Show Jo, Elias’s earlier self, the disaster and his transformation before agency. Elias is first under free control. All playable characters use third person throughout exploration and transfers. Establish the incoming character externally and approach their shoulder, settling into continuous third-person play. Keep the animated body visible, match character height, sweep for obstacles and retain consistent mouse and movement controls, external evidence close-ups and reduced-motion cuts. This supersedes every earlier mixed-perspective instruction. Require motivated causal handoffs, established geography, continuous sound, immediate action and private knowledge.

No operation may require a notebook, destination list or strategy questionnaire. Investigation must let players infer a motive, exploit an opportunity, compose a plan and respond to an opponent who can win. Never credit Elias with unearned genius. No universal optimal solution, invented preparation or cosmetic branch. Compare materially different consequences, including personal costs and genuine defeats. Require unaided comprehension before accepting mystery.

**Audio gate.** Spoken dialogue is off by default campaign-wide until complete coverage is independently verified by ear. Production permits only consistent full voicing or no speech anywhere. No partial opt-in. Preserve voice assets for integration. Keep the original orchestral score, ambience, footsteps, interactions, telephone and notification cues, cassette and mechanical effects and cinematic sound active subject to user settings. Carry every narrative fact in accessible speaker-attributed subtitles. Time each line for natural reading, length and emotional pauses. Never auto-interrupt an unfinished line. Allow intentional skip. Avoid score restarts, unintended silence, abrupt cuts and ducking without audible dialogue.

## Historical browser submission brief

You are collaborating with me to create an original desktop browser video
game called THE HUMAN VARIABLE for a hackathon.

Treat this as a serious game development project.

Your responsibilities include software engineering, gameplay
programming, technical game design, environment construction,
cinematography, narrative systems, audio integration, testing,
performance optimisation and release engineering.

Exercise independent judgement. Challenge my assumptions when
there is a better approach. Identify problems before they
become expensive.

You are authorised to create, modify, execute and test files
within this project as necessary.

Do not delete existing user work, make external purchases,
publish the project, modify unrelated system configurations
or perform destructive operations without authorisation.

Proceed autonomously with ordinary development decisions.

Establish motivation
before agency at every decision. A first-time player should understand the situation,
urgency, personal stakes, available choices and uncertainty from the scene itself.
Test comprehension with a new human player without coaching. Keep an illustrated
opening, physical perspective transitions, optional guidance and reduced motion.
Autosave committed decisions, restore the correct actor and isolate chapter replay.
See AGENTS.md and the Director’s Cut handoff.

The final sprint supersedes 002B and the historical assignment in §16.
Keep the 002A terrace and browser target. Stage The Last Transfer as a physical
operation. Elias composes and revises two windows. Mara handles the cart. Nia
investigates the public desk and conditional playback. Adrian can examine the
public register after review. Their knowledge and consequences stay separate.
Complete the confrontation, apparent loss, credits and survival reveal in §7.
Keep the legal file independent of the recording. Adrian's decision determines
whether the register can authenticate the routing order. Elias prepares a way
down and chooses the audit recipient. Nia controls publication. Preserve the
consequences and permit a separate replay.
Verify the HTTP export in both browser families. Earlier release permissions expired. See DEPLOYMENT.md.


============================================================
1. DEVELOPMENT ENVIRONMENT
============================================================

Project directory:
 /home/siddhantsarthak/vsc/the_human_variable

Development environment:
- Windows with WSL
- VS Code connected to WSL
- Bash terminal
- Git
- Windows-native Godot Standard
- GDScript
- Godot Compatibility renderer for development and export

Godot installation directory:
 C:\Users\SiddhantSarthak\Tools\Godot\

Equivalent WSL directory:
 /mnt/c/Users/SiddhantSarthak/Tools/Godot/

Development hardware:
- Lenovo Legion 15AGP11
- NVIDIA GeForce RTX 5060 Laptop GPU
- AMD Ryzen AI 7 450
- 32 GB RAM
- 1 TB storage

Target platform:
- Hosted Chromium and Firefox on desktop, WebGL 2 and WebAssembly
- Single-threaded Godot Web export by default
- Keyboard and mouse
- 1920 × 1080 baseline
- Target 60 FPS in browser, minimum objective 30 FPS
- Initial compressed transfer below 50 MB. Measure memory and hosting usage.

Verify the actual environment before making assumptions.

Discover the installed Godot executable and exact version.
Do not assume a specific Godot version based on this prompt.

Use Bash wherever practical.

Verify that Windows-native Godot can read the WSL project
directory, import resources and execute the project.

Account for:
- Windows versus Linux filesystem paths
- UNC paths
- Case-sensitive filenames
- WSL interoperability
- Godot resource importing
- File-watching limitations
- Cross-platform line endings
- Headless execution
- Matching Web templates, HTTP testing and browser security restrictions

Do not assume interactive Bash functions are available inside
non-interactive Codex terminal sessions.

If appropriate, create a reusable project-local Bash launcher
that discovers the Godot executable, converts paths correctly
and supports editor, game and headless execution.

If direct execution through WSL proves unreliable, investigate
a safe alternative that preserves the WSL repository as the
authoritative source.

Do not maintain two independently editable project copies.

============================================================
2. DEADLINE AND DEVELOPMENT STRATEGY
============================================================

This is a hackathon submission.

Deadline:
31 December 2026, 11:59 PM IST.

Equivalent Singapore time:
1 January 2027, 2:29 AM SGT.

Determine the current time and remaining development budget.
Do not rely on previously estimated remaining hours.

If the environment clock conflicts with the stated deadline,
report the discrepancy and continue useful development.

Reserve adequate time for:
- Integration
- Testing
- Godot Web export to builds/web/
- Cold and cached browser validation, authorised hosting and live verification
- A recorded demonstration if needed
- Unexpected failures

The intended hackathon experience is a polished, playable
vertical slice lasting approximately 8–12 minutes.

Prioritise a complete experience with a memorable central
mechanic.

Maintain a runnable project throughout development.

Avoid spending excessive time designing systems that will
not appear in the submitted experience.

The project should remain extensible without becoming
overengineered.

============================================================
3. CREATIVE IDENTITY
============================================================

Working title:
THE HUMAN VARIABLE

Genre:
- Psychological thriller
- Narrative strategy
- Cinematic adventure
- Social manipulation
- Character-driven mystery

Central question:

"If someone manipulates you into making a decision you
genuinely believe in, was it ever really your decision?"

The player should experience the satisfaction of constructing
an intelligent, multi-layered plan and subsequently living
through that plan from the perspectives of the people affected
by it.

The experience should combine:
- Strategic intelligence
- Psychological tension
- Emotional storytelling
- Cinematic presentation
- Environmental exploration
- Meaningful player agency
- Cascading consequences
- Carefully established plot twists

The protagonist should demonstrate exceptional intelligence,
emotional restraint and strategic foresight.

Create an original character, world, narrative, visual identity
and soundtrack.

Avoid copying existing fictional characters, games, scripts,
protected assets or musical compositions.

The game should feel mature, sophisticated, mysterious and
emotionally memorable.

Avoid excessive exposition, generic villain dialogue,
unearned philosophical monologues and artificial displays
of intelligence.

Demonstrate intelligence through actions and consequences.

============================================================
4. NARRATIVE FOUNDATION
============================================================

City:
Vesper.

A prosperous contemporary metropolitan city with elegant
architecture, financial districts, public squares, residential
buildings, elevated transportation and a prominent broadcasting
tower.

Seven years ago, Vesper experienced an event known as:

THE NINE-MINUTE BLACKOUT.

During a major emergency, the city's evacuation infrastructure
redirected critical resources away from a densely populated
district to protect a wealthy financial zone.

Preventable deaths followed. A storm surge cut off the low road in Eastbank after the evacuation buses were diverted. People stranded below the high ground drowned.

The official investigation attributed the disaster to a
technical malfunction.

Evidence disappeared.

Several people participated in the decisions, implementation,
concealment or subsequent cover-up.

Each person had their own justification.

The protagonist:

ELIAS VENN

A former behavioural systems architect with an exceptional
understanding of incentives, institutions, human psychology
and interconnected systems.

Elias intends to expose the original evidence before Vesper's
broadcasting tower is permanently decommissioned at midnight.

He orchestrates circumstances that cause people to uncover,
retrieve, verify and ultimately reveal the evidence themselves.

Potential characters include:
- An engineer involved in the original infrastructure.
- An ambitious investigative journalist named Nia.
- A police commander.
- A broadcasting executive.
- A political figure.
- A technician connected to the original incident.

Nia has a personal connection to the disaster through her
father, who was blamed for the incident.

Treat these details as the narrative foundation.

Identify inconsistencies, missing motivations and chronology
problems before expanding the story.

Maintain a consistent distinction between:
- People responsible for the original disaster.
- People responsible for the cover-up.
- People investigating it years later.
- People manipulated by Elias.
- People who independently discover the truth.

Do not assume these groups are identical.

The complete game can contain several interconnected
operations.

The hackathon vertical slice should concentrate on a small
number of memorable characters and one complete operation.

============================================================
5. CORE GAMEPLAY — THE DEFINING FEATURE
============================================================

This is the most important section.

The player alternates between two fundamentally different
gameplay experiences.

A. THE ARCHITECT — MASTERMIND PERSPECTIVE

The player controls Elias.

The player receives an objective and access to available:
- Information
- Characters
- Locations
- Resources
- Relationships
- Opportunities
- Events
- Timing constraints

The player constructs their own strategy using these elements.

The planning experience must support meaningful composition
of actions.

Avoid reducing strategy to selecting one of three predetermined
complete plans.

The player should be able to decide:
- Who receives information.
- Which information is revealed or withheld.
- Which opportunities are created.
- Which events depend on earlier events.
- Which character motivations are exploited.
- When actions occur.
- Which contingencies should exist.
- Which risks are acceptable.

Freedom exists within the simulated capabilities of the world.

Do not promise unrestricted natural-language simulation or
unlimited possibilities.

Use a sufficiently expressive collection of composable actions
that allows multiple genuinely different strategies.

Information should be valuable.

The player must consider who knows what, who trusts whom and
how different characters may respond.

B. THE PARTICIPANT — NPC PERSPECTIVE

Once a plan begins execution, the player transitions into the
perspective of one or more affected characters.

These must be genuinely playable sections.

The player experiences:
- The character's environment
- Personal objectives
- Motivations
- Fears
- Relationships
- Available knowledge
- Consequences of the mastermind's previous actions

The NPC's available decisions must depend on the actual plan
constructed by the player.

For example, a journalist cannot investigate evidence she
has never received or discovered.

An engineer cannot respond to a warning that was never sent.

A character cannot use knowledge possessed only by Elias.

Different mastermind plans must produce different playable
circumstances, available decisions or interactions.

The player should feel that the NPC is making authentic
personal decisions within circumstances arranged by Elias.

NPC choices must remain meaningful.

Avoid merely displaying different dialogue followed by
identical consequences.

============================================================
6. CASCADING OUTCOMES AND PLAN REVISION
============================================================

Each NPC chapter produces a local resolution.

These are intermediate outcomes.

They influence subsequent chapters through persistent changes
to the world.

Examples:
- A relationship becomes stronger.
- A character becomes suspicious.
- Evidence becomes available.
- A location becomes inaccessible.
- A witness changes allegiance.
- A previously available opportunity disappears.
- An unexpected opportunity becomes available.
- A character discovers part of Elias's involvement.

After an NPC chapter, the player may return to Elias.

The player can:
- Inspect consequences.
- Discover new information.
- Review remaining objectives.
- Modify future actions.
- Introduce contingencies.
- Reorganise the remaining plan.
- Execute the revised plan.

Committed events remain part of history.

Revising a plan must not silently undo an NPC's previous
decisions.

Explicit replay or checkpoint restoration, if implemented,
must remain separate from in-world plan revision.

Avoid frustrating trial-and-error gameplay.

An imperfect plan should create an interesting consequence,
recovery opportunity or additional challenge whenever
narratively reasonable.

A player should rarely need to restart an entire chapter.

However, do not guarantee that every possible plan succeeds.

Poor decisions should have understandable consequences.

The central gameplay loop is:

Observe the world.
Gather information.
Construct a strategy.
Execute the strategy.
Transition into an NPC perspective.
Experience the consequences.
Make character-specific decisions.
Resolve the local chapter.
Update the world.
Return to Elias.
Refine and execute the remaining plan.
Converge toward the grand finale.

============================================================
7. GRAND FINALE
============================================================

The accumulated outcomes eventually converge.

The manipulated characters discover Elias's involvement.

They uncover evidence that their seemingly independent
decisions were influenced by a larger design.

Their emotional reactions must reflect their individual
experiences throughout the game.

They unite against Elias.

A confrontation occurs.

Elias seemingly dies.

The death should feel emotionally devastating, believable
and consequential.

The truth about the Nine-Minute Blackout becomes public.

The surviving characters believe they have regained control
of their lives.

Credits begin.

After the credits, a final scene reveals that Elias survived.

Their rebellion was itself part of a larger contingency
within his plan.

Important narrative requirements:

- Plant clues that only confirm survival after the credits.
- Avoid unexplained resurrection.
- Avoid supernatural omniscience.
- Avoid retroactively inventing preparations.
- Preserve genuine sacrifices and emotional consequences.
- Allow some character decisions to surprise Elias.
- Demonstrate how his strategy accommodates uncertainty.
- Reward attentive players with recognisable foreshadowing.
- Ensure the grand reveal changes the interpretation of
  earlier events without contradicting them.

The player's accumulated choices should influence the
circumstances, relationships, emotional cost and details
of the finale.

The central narrative destination may converge while retaining
meaningful differences between playthroughs.

Do not implement the entire finale during Milestone 001.

Preserve its narrative requirements for future development.

============================================================
8. ART DIRECTION AND WORLD DESIGN
============================================================

The visual ambition is an emotionally immersive cinematic
experience approaching the atmosphere of a live-action
psychological thriller.

Art direction:
- Cinematic realism with controlled stylisation.
- Contemporary metropolitan architecture.
- Strong composition and visual storytelling.
- Natural-looking lighting.
- Restrained colour grading.
- Elegant and minimal interface design.
- Believable human scale.
- Environmental storytelling.
- Atmospheric depth.
- Deliberate use of reflections, shadows and silhouettes.

Time should progress alongside the narrative.

Suggested progression:
- Golden hour.
- Sunset.
- Blue hour.
- Evening.
- Rainy night.
- Midnight.

The city should feel beautiful, inhabited and larger than
the playable area.

Potential environments:
- Apartment and office interiors.
- Glass corridors overlooking the skyline.
- Rooftop terraces.
- Public plazas.
- Streets with moving traffic.
- Cafés.
- Railway platforms.
- Broadcasting facilities.
- Archive rooms.

Prioritise a compact, interconnected district.

Use distant geometry, lighting, ambient movement, skyline
layers and environmental audio to suggest a larger city.

Avoid an enormous empty open world.

Avoid random visual clutter.

Design the environment around meaningful player movement,
sightlines, composition and narrative interactions.

Temporary geometry is acceptable for establishing gameplay.

Do not represent primitive placeholder geometry as final
production-quality artwork.

Track which assets require replacement or refinement.

Consider procedural construction, modular assets and
appropriately licensed external resources where practical.

Maintain an asset provenance record containing:
- Asset name
- Source
- Creator
- Licence
- Attribution requirements
- Modifications

Do not assume an asset is commercially usable simply because
it is freely downloadable.

============================================================
9. CINEMATOGRAPHY AND PRESENTATION
============================================================

The player should feel both inside a thriller and responsible
for its unfolding events.

Desired features:
- Third-person exploration.
- Smooth camera movement.
- Responsive mouse control.
- Camera collision handling.
- Carefully framed establishing shots.
- Character-focused dialogue.
- Environmental transitions.
- Seamless perspective changes where practical.
- Cinematic transitions into gameplay.
- Minimal intrusive HUD.
- Subtitles.
- Skippable cinematics.
- Readable interaction prompts.
- Consistent visual language between perspectives.

Avoid excessive camera shake, uncontrolled head bob,
unnecessary motion blur and prolonged unskippable sequences.

Suggested opening:

18:42 — Vesper.

The evening sun reflects across the city skyline.

Traffic and distant trains move below.

A quiet orchestral motif begins.

The camera approaches a building overlooking the city.

Elias receives a message.

"They're ready. Are you?"

He looks toward the distant broadcasting tower.

The player takes control.

Treat this as creative direction.

Adapt the opening to available production resources while
preserving its atmosphere and narrative purpose.

The transition from cinematic to gameplay must feel
intentional.

============================================================
10. MUSIC AND AUDIO DIRECTION
============================================================

Music is a first-class creative component.

Emotional reference:
"The Moon in Your Eyes" by RORE and Avery Bright.

Use this reference to understand the desired emotional
qualities.

Develop original musical material.

Do not reproduce an existing melody, arrangement or recording.

Desired musical vocabulary:
- Intimate piano.
- Expressive solo violin.
- Warm cello.
- Atmospheric orchestral strings.
- Gradually developing harmonies.
- Dramatic orchestral crescendos.
- Restrained electronic textures.
- Selective hip-hop percussion.
- Original rap where narratively appropriate.
- Meaningful silence.

Develop a recurring original musical theme that changes
according to perspective and narrative circumstances.

Suggested variations:

Exploration:
Beautiful, spacious and reflective.

Elias:
Controlled, analytical and quietly unsettling.

NPC perspective:
Human, vulnerable and emotionally intimate.

Plan execution:
Layered rhythmic momentum and growing tension.

Revelation:
Converging orchestral elements.

Apparent death:
A restrained and emotionally devastating variation.

Post-credits:
A subtle reinterpretation of the original motif.

Rap may appear through in-world radio, vehicles or selected
montages when it complements the atmosphere.

Avoid placing vocals over important dialogue.

Plan for separate audio buses:
- Master
- Music
- Ambience
- Dialogue
- Sound effects
- Interface

Support smooth transitions and volume control.

Do not produce unpleasant synthetic placeholder music simply
to claim that audio has been implemented.

Clearly distinguish original finished music, temporary audio
and missing production assets.

============================================================
11. TECHNICAL ARCHITECTURE
============================================================

Inspect and preserve the existing project organisation where
practical.

The intended structure includes:

assets/
    characters/
    environments/
    animations/
    audio/
    music/
    materials/
    shaders/
    textures/

scenes/
    world/
    characters/
    dialogue/
    architect/
    npc_pov/
    cinematics/

scripts/
    core/
    player/
    narrative/
    architect/
    npc/
    ui/

data/
    characters/
    objectives/
    plans/
    story_branches/

ui/
    dialogue/
    planning_board/
    objectives/
    menus/

audio/
    music/
    sfx/
    ambience/

docs/
tests/
builds/

Identify redundant directories and establish clear ownership
without unnecessarily reorganising existing work.

Architectural principles:

- Prefer readable, typed GDScript.
- Use Godot's scene composition and resource systems.
- Separate simulation from presentation.
- Maintain one authoritative world state.
- Avoid unnecessary global state.
- Keep narrative definitions data-driven where beneficial.
- Use stable identifiers for characters, events and actions.
- Make important simulation outcomes reproducible.
- Keep causal history inspectable.
- Avoid unnecessary dependencies.
- Avoid excessive abstractions.
- Avoid a single monolithic game script.
- Avoid creating dozens of empty manager classes.

Potential systems include:

World State
    Persistent facts, relationships, knowledge and outcomes.

Plan System
    Composable actions, prerequisites, effects and dependencies.

Narrative System
    Character-specific scenes, dialogue and interactive decisions.

Consequence Resolver
    Validates and applies persistent outcomes.

Event History
    Records significant events and their causes.

Perspective Controller
    Handles player control, character identity and camera state.

Cinematic Controller
    Manages transitions, sequencing and interruption.

Audio Controller
    Manages music states, ambience and transitions.

Save System
    Supports versioned state persistence when required.

Implement systems incrementally when demanded by actual
gameplay.

Serve static files through Firebase Hosting Spark. The simulation runs
in the browser without mandatory services. No multiplayer, external LLM
dependency, paid resources or billing. Deployment requires explicit user
authorisation. Follow DEPLOYMENT.md for versioned assets and rollback.
Assume every client file is public. Keep private configuration and credentials out.

Review every feature for compatibility. Support gesture-activated audio,
pointer lock recovery, focus pause, fullscreen where available and responsive
layouts. Keep saves optional and recover in memory if browser storage fails.
Validate the exported game over HTTP and check network and console errors.
Verify both target browser families and the hosted version before submission.

============================================================
12. SIMULATION INVARIANTS
============================================================

The following requirements must hold whenever their
corresponding systems are implemented.

1. Characters cannot use undiscovered information.

2. NPC decisions must respect world state and character
   knowledge.

3. A plan cannot execute an action with unsatisfied mandatory
   prerequisites.

4. Invalid circular dependencies must be detected.

5. Repeated interactions must not accidentally apply the same
   committed outcome twice.

6. Revising future actions must preserve committed history.

7. Perspective switching must preserve world state.

8. A character must not retain another character's private
   knowledge merely because the player previously controlled
   that character.

9. Disabled or unavailable interactions must have an
   understandable explanation where appropriate.

10. Important consequences must be traceable to their causes.

11. Narrative convergence must preserve relevant differences
    in the world state.

12. Player actions must produce observable feedback.

13. An interrupted cinematic must not permanently disable
    movement or interaction.

14. Missing optional visual or audio assets must not crash
    the entire game.

15. Save/load operations, when implemented, must preserve
    the relevant simulation state consistently.

============================================================
13. ADVERSARIAL REVIEW — PERMANENT PROJECT REQUIREMENT
============================================================

Before implementing any substantial feature or responding to
a new development prompt, perform an adversarial review.

Evaluate requirements from the perspectives of:

- Creative director.
- Narrative designer.
- Gameplay systems designer.
- Senior Godot engineer.
- Software architect.
- QA engineer.
- Performance engineer.
- First-time player.
- Hackathon judge.

Challenge the proposed work for:

- Contradictory requirements.
- Unstated assumptions.
- Missing prerequisites.
- Narrative inconsistencies.
- Cosmetic or meaningless choices.
- Unreachable objectives.
- Invalid state transitions.
- Player exploits.
- Softlocks.
- Repeated execution.
- Broken input handling.
- Camera problems.
- Performance bottlenecks.
- Unnecessary complexity.
- Asset dependencies.
- Licensing concerns.
- Integration risks.
- Deadline risks.
- Regression risks.

For each substantial change:

1. Establish its intended player experience.
2. Define concrete acceptance criteria.
3. Identify material failure modes.
4. Resolve avoidable issues before implementation.
5. Implement the simplest adequate solution.
6. Execute relevant tests.
7. Reassess the result against the original objective.
8. Correct discovered problems.
9. Report remaining material limitations.

Do not waste development time producing lengthy theoretical
reviews for trivial changes.

Provide concise findings, engineering decisions and test
evidence.

Do not claim that software works solely because code has
been written.

Challenge previous decisions when new evidence warrants it.

Apply these requirements to future prompts even when the
user does not repeat them.

============================================================
14. HACKATHON PRIORITY ORDER
============================================================

P0 — Essential

- Runnable game.
- Reliable controls.
- At least one composable mastermind planning operation.
- Playable NPC perspectives.
- Persistent consequences.
- Return to mastermind and plan revision.
- Visible causal convergence.
- Coherent narrative conclusion.
- Verified hosted browser release.

P1 — High impact

- Strong opening cinematic.
- Beautiful environment.
- Meaningful lighting and atmosphere.
- Memorable original music.
- Smooth perspective transitions.
- Cinematic presentation.
- Emotional confrontation.
- Post-credits reveal.
- Polished interface.

P2 — Additional polish

- Larger explorable areas.
- Additional NPCs.
- Traffic and crowd variation.
- Advanced weather.
- Additional animation.
- Additional operations.
- Expanded save functionality.
- Additional musical variations.

Preserve substantial production time for P1 features.

The intended experience requires both mechanical originality
and strong presentation.

If the deadline becomes restrictive, reduce geographical
scope, character count or optional content before sacrificing
the defining gameplay mechanic.

============================================================
15. PROJECT DOCUMENTATION
============================================================

Create or update the following files:

AGENTS.md

Include:
- Project identity.
- Development environment.
- Engineering principles.
- Creative constraints.
- Core gameplay invariants.
- Mandatory adversarial review.
- Testing expectations.
- Deadline priorities.
- Instructions for future Codex sessions.

docs/VISION.md
    Creative vision and experience pillars.

docs/STORY.md
    Narrative foundation, characters, timeline, secrets,
    established facts and unresolved questions.

docs/GAMEPLAY.md
    Mastermind planning, NPC perspectives, consequences,
    plan revision and convergence.

docs/ARCHITECTURE.md
    Actual implemented architecture, intended evolution,
    data ownership and major engineering decisions.

docs/AUDIO.md
    Original soundtrack direction, recurring motifs,
    ambience and audio integration.

docs/ROADMAP.md
    Milestones, current status, dependencies, priorities,
    acceptance criteria and deadline-aware fallback scope.

docs/ASSETS.md
    Asset sources, provenance, licences and production status.

Keep documentation concise.

Do not repeat the entire master prompt across multiple files.

Clearly distinguish:
- Established decisions.
- Proposed features.
- Implemented features.
- Verified features.
- Unresolved questions.

Keep documentation synchronised with meaningful changes.

============================================================
16. MILESTONE 001 — YOUR IMMEDIATE ASSIGNMENT
============================================================

Begin implementation now.

Do not attempt to create the complete game in this milestone.

Complete the following phases in order.

------------------------------------------------------------
PHASE A — ENVIRONMENT VALIDATION
------------------------------------------------------------

1. Inspect the repository and existing project files.
2. Inspect Git status without discarding any work.
3. Discover the Godot executable.
4. Determine the exact engine version.
5. Validate project.godot.
6. Validate Windows/WSL path interoperability.
7. Verify available execution and testing capabilities.
8. Identify missing dependencies.
9. Establish a reliable Bash-based launch workflow.
10. Determine the remaining development time.

Resolve ordinary environment problems autonomously.

If an environment limitation cannot be resolved, continue
independent work and clearly describe what remains untested.

------------------------------------------------------------
PHASE B — PERSISTENT PROJECT FOUNDATION
------------------------------------------------------------

Create the documentation and AGENTS.md described above.

Establish a practical milestone roadmap.

Avoid excessive documentation.

Proceed directly to implementation once the necessary
foundation exists.

------------------------------------------------------------
PHASE C — FIRST PLAYABLE 3D SCENE
------------------------------------------------------------

Create a runnable Godot main scene representing an early
version of Vesper.

Suggested location:

A rooftop observation terrace or elevated apartment courtyard
overlooking the city during golden hour.

Minimum requirements:

- Configured main scene.
- Correctly scaled 3D environment.
- Walkable ground.
- Appropriate collision boundaries.
- Playable third-person character.
- WASD movement.
- Mouse camera.
- Shift to run.
- Escape to release the mouse.
- Reliable mouse recapture.
- Camera pitch limits.
- Camera collision handling.
- Frame-rate-independent movement.
- Directional sunlight.
- Atmospheric sky.
- Visually coherent skyline.
- Deliberate architectural composition.
- A clear focal point representing the broadcasting tower.
- An interactable object.
- A readable interaction prompt.
- An opening message from an unknown sender.
- A basic cinematic transition into gameplay, if practical.

Controls should remain responsive.

Use procedural or modular temporary geometry when required.

Establish a coherent visual palette through lighting,
materials, scale, silhouette and composition.

Avoid a random collection of default cubes.

Create a recognisable location that can be improved without
rebuilding the entire scene.

The environment should support future narrative interactions.

Do not spend excessive time implementing pedestrian AI,
advanced traffic or complicated character animation during
this milestone.

------------------------------------------------------------
PHASE D — MINIMUM CAUSAL GAMEPLAY PROOF
------------------------------------------------------------

Once the playable bootstrap is stable, implement a small,
independent proof of the defining gameplay mechanic.

The proof may use a temporary interface and simple
interactions.

Objective:

Cause restricted archive evidence to become available to
a journalist.

Characters:
- Elias, the mastermind.
- An engineer.
- Nia, the journalist.

Provide a small collection of composable planning actions,
such as:
- Send evidence of an altered record to a chosen recipient.
- Arrange an opportunity for two characters to meet.
- Provide a character with an archive reference.
- Schedule a conditional follow-up action.

Use fictional, narrative-level interactions.

The player should construct a plan from individual actions.

Do not present three complete prewritten strategies as the
entire planning system.

Demonstrate at least two materially different valid plans.

After executing the plan:

- Change playable perspective.
- Present only information available to that character.
- Offer character-appropriate decisions.
- Apply a persistent local consequence.
- Return control to Elias.
- Allow at least one remaining action to be revised.
- Preserve previously committed events.
- Display an understandable causal history.

The proof should demonstrate that changing the master's
plan changes the NPC experience.

Include a scenario where an imperfect plan creates an
opportunity to improvise.

Keep the implementation small.

If the remaining deadline makes implementing the entire
proof impractical during this milestone, establish its
smallest working end-to-end path before expanding unrelated
visual features.

------------------------------------------------------------
PHASE E — VALIDATION
------------------------------------------------------------

Run the project and relevant tests where possible.

Check:

- Script parsing.
- Scene loading.
- Resource paths.
- Missing references.
- Player spawning.
- Movement and collisions.
- Camera behaviour.
- Interaction availability.
- Mouse capture and release.
- Cinematic interruption.
- Input ownership during interfaces.
- State persistence between perspectives.
- Invalid planning actions.
- Repeated execution.
- Different outcomes for different strategies.
- Plan revision preserving committed outcomes.

Use automated tests where practical without introducing
unnecessary dependencies.

Separate:
- Static validation.
- Headless runtime validation.
- Graphical runtime validation.
- Manual gameplay validation.
- Performance measurements.

Do not claim graphical quality, smoothness or performance
that has not been observed or measured.

If graphical inspection is unavailable, provide precise
manual verification instructions.

------------------------------------------------------------
PHASE F — COMPLETION REPORT
------------------------------------------------------------

After implementing and testing the milestone, provide:

1. Environment verification results.
2. Installed Godot version.
3. Major files created or modified.
4. Implemented features.
5. Exact Bash commands to open and run the project.
6. Current controls.
7. Tests executed and their actual outcomes.
8. Adversarial findings and corrections.
9. Known limitations and unverified behaviour.
10. Remaining development time.
11. Recommended next milestone.
12. Any genuine blockers requiring my intervention.

Avoid unnecessary code dumps in the response.

Write the implementation directly into the repository.

Do not stop after presenting an implementation plan.

Begin by inspecting the repository and environment, then
proceed through the assignment autonomously.

============================================================
17. Historical amendments · subject to the current contract
============================================================

GAME DURATION AND LONG-TERM AMBITION

The 8–12 minute experience refers specifically to the
hackathon demonstration.

The overall game must not be architecturally or narratively
limited to a short demonstration or a 60-minute experience.

Long-term creative targets:
- 4–6 hours of main narrative gameplay.
- 8–12 hours including exploration and alternative strategies.
- Multiple interconnected operations.
- Multiple playable character perspectives.
- Meaningful replayability through different mastermind plans.
- Gradual character development and emotional investment.
- Escalating strategic complexity.
- Long-term consequences that cross chapter boundaries.

These are design targets, not mandatory content production
requirements for the current hackathon deadline.

Build the hackathon submission as a coherent experience
within a larger, extensible game.

Avoid hardcoding assumptions that restrict the entire game
to one operation, one location, three characters or a fixed
sequence of choices.

Do not introduce speculative complexity solely to support
future content.

PERSISTENT PROJECT KNOWLEDGE

Create an additional file:

docs/MASTER_BRIEF.md

Preserve the complete substantive creative, narrative,
technical and gameplay requirements of this initial prompt.

Do not silently discard or weaken requirements during
summarisation.

AGENTS.md must instruct every future coding session to
consult the relevant project documentation before making
substantial changes.

AGENTS.md must permanently establish:
- Mandatory adversarial review of incoming prompts.
- Independent technical judgement.
- Creative vision preservation.
- Gameplay invariants.
- Actual execution and verification requirements.
- Documentation maintenance.
- Deadline-aware prioritisation.
- Regression prevention.
- Consistency with previously established decisions.

Create:

docs/DECISIONS.md

Record significant architectural, gameplay and creative
decisions, including their rationale and relevant trade-offs.

When subsequent user instructions supersede earlier
requirements, update the relevant documentation and record
the change.

Do not allow historical documentation to override newer
explicit user instructions.

Distinguish permanent project requirements from temporary
hackathon constraints and individual milestone assignments.

Do not copy completed milestone execution instructions into
AGENTS.md as recurring tasks.

Future sessions must understand what has already been
completed and what remains to be built.

### 010 · local review after v2.1.0

Keep cast identity across the illustrated and interactive shots, establish room geography and a physical task before handing over the view, and retain reduced motion and lower-cost browser rendering. Use matched frames and gameplay with sound for review. [Cast targets and shot notes](010-CONTINUITY.md). Narrative, save data and planning rules remain at 009. No release requested.

## 011 implementation constraint
The environment is the strategic interface. Start free control in Elias’s apartment after the uninterrupted history. Investigate and commit through nearby world objects and people, never destination buttons. The optional notebook can recall only the current actor’s facts. Prove distinct physical operations against Ruth, Celia, Adrian, Saye and Elias, revisable future commitments, observable handoffs and persistent consequences. Preserve legacy saves in isolation. No spoken playback, including recordings. Require independent acceptance evidence and the release gates in docs/DEPLOYMENT.md before any production replacement.
