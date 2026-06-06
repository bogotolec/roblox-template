# Roblox template

This is ready to use roblox template with set up tools. This template has an specific 
structure which is used by almost all of our projects.

# Structure

## CI-CD pipeline

### Branches

You have 2 shared branches: `dev` and `main`. First one is used as branch for development, second
one as release-candidate. You can push changes to main only from dev.

Every feature is made in separate newly-created branch (based on `dev`) and merged through pull
request into the `dev` on finishing.

### CI-CD steps

1. Start implementing a feature
* **What to do:** Create a new branch based on `dev` and implement the feature. Test locally.

2. `ci`: Feature is implemented
* **What to do:** Create a pull request into `dev`.
* Automated linting, styling and testing checks are started.
* You can approve pull request only after these checks are successfully completed.
* If some checks are failed, someone has to fix problems.

3. `deploy-test`: Feature is merged into `dev`.
* All the places of the project are automatically rebuilt and published into the TEST experience.
* You can visit the TEST experience to test the feature on Roblox servers.

4. `deploy-rc`: Features are collected to an update. 
* **What to do:** Create a pull request from `dev` into `main`.
* Merge (NOT squash-and-merge) a pull request.
* All the places of the project are automatically rebuilt and published into the RC experience.
* You can visit the RC experience to test the update as it is production.

5. `deploy-prod`: Update is approved and ready to publish.
* **What to do:** Create release based on `main`.
* Submit a release with a tag representing version of your update.

## Experiences

This template uses 4 Roblox experiences for different stages of development:

* `DEV`: This experience contains your assets. You use this experience as source of **Workspace**,
**ReplicatedStorage**, **ReplicatedFirst**, **ServerStorage**, **MaterialService**, **Lighting**, **SoundService**. 
* `TEST`: CI/CD set up to automatically publish experience to TEST on every commit to the branch
**dev**.
* `RC`: "Release Candidate", CI/CD set up to automatically publish experience to RC on every commit
to the branch **main**. It is designed to simulate and test updates before publishing to the prod.
* `PROD`: "Production", CI/CD set up to automatically publish experience to PROD on release. Only
this place have to be public, since players are playing here.

# Work pipeline

In your DEV place, you can create and access folders called `Prefabs` in following services:
* ServerStorage
* ServerScriptService
* ReplicatedStorage
* ReplicatedFirst
* SoundService

To updated this prefabs in your project, press `ctrl`+`shift`+`b` in vscode and select
`Build resources`

`common` prefabs/code can be accessed in every other place.

# Initial Setup

## Set up repository secrets on GitHub

* `ROBLOX_API_KEY`: should have `universe-places:write` (for saving place)
and `universe:write` (for restarting servers) scopes in TEST, RC and PROD experiences.
* `ROBLOX_TEST_API_KEY`: should have `universe-places:write` (for saving place) and
`luau-execution-session:write` (for running tests) scopes in specified test 
place. It can be any place, even a single one for several projects or some place in DEV/TEST.
This place will be used to publish and run tests of your code, so it will always override, do
not use any of asset or playable places.

Api keys can be created at https://create.roblox.com/dashboard/credentials.

> [!WARNING]
> Do not show api keys to anyone and do not save them elsewhere.
> If you need to change them later, you can re-generate and update them.

## Create main branch

Just simply create a **main** branch based on **dev** and push to github.

*Initially, you will see that all the actions are running automatically and fail.*
*Ignore that now, everything will be ok after you finish setup.*

## Change places and experiences ids

For comfortability, write out ids of all the places and experiences. Change ids/names in following places:

* `PlacesConfig.json`
* `.vscode/tasks.json` (place names in options of inputs, at the bottom of the file)
* If you plan to use testing, fill ids in `.github/workflows/ci.yaml`. If not, remove this job.

Note that `common` place is unique: it must present in the dev branch. Assets from `common` will
be accessible in any other place.

## Setup wally.toml

If you plan to use packages, write dependencies.

If you plan tu publish package, write publish information.

## Run configuration

1. In vscode, press `ctrl`+`shift`+`b` and select `Generate project files`. This will generate
`default.project.json`, `build/*.project.json` and initialize `src/` folder for your places
written in `PlacesConfig.json`

2. In vscode, press `ctrl`+`shift`+`b` and select `Install wally packages`. This will create
folders `Packages`, `DevPackages` and `ServerPackages`, which are excluded from git and can
be accessed through your code.

3. In vscode, press `ctrl`+`shift`+`b` and select `Build resources` for each of your places. This
will generate `resources/` folder and fill it with `.rbxm` files downloaded from your DEV place.

# Tools and extensions to use

## Absolutely required

*For some tools old version are provided. If you want to use new versions, you have*
*to change them in configs.*

* [Rojo v7.6.1](https://github.com/rojo-rbx/rojo/releases/tag/v7.6.1) 
* [Selene v0.30.1](https://github.com/Kampfkarren/selene/releases/tag/0.30.1) + [Vscode extension](https://marketplace.visualstudio.com/items?itemName=Kampfkarren.selene-vscode)
* [Stylua v2.4.1](https://github.com/JohnnyMorganz/StyLua/releases/tag/v2.4.1) + [Vscode extension](https://marketplace.visualstudio.com/items?itemName=JohnnyMorganz.stylua)
* [Lune v0.9.0](https://github.com/lune-org/lune/releases/tag/v0.9.0)

## Required if you want to use all the features of this template

*If you won't, you have to manually erase some parts of the project template*

* [run-in-roblox v0.3.0](https://github.com/rojo-rbx/run-in-roblox/releases/tag/v0.3.0)
* [Wally v0.3.2](https://github.com/UpliftGames/wally/releases/tag/v0.3.2)
* [Wally-package-types v1.6.2](https://github.com/JohnnyMorganz/wally-package-types/releases/tag/v1.6.2)

## Suggested

* [LuauLSP](https://marketplace.visualstudio.com/items?itemName=JohnnyMorganz.luau-lsp)
* [Code Spell Checker](https://marketplace.visualstudio.com/items?itemName=streetsidesoftware.code-spell-checker) + \<Language\> Code Spell Checker
* [RainbowCSV](https://marketplace.visualstudio.com/items?itemName=mechatroner.rainbow-csv)
* [UI-labs](https://ui-labs.luau.page/)

# How to run tests

Tests can be ran with [run-in-roblox](https://github.com/rojo-rbx/run-in-roblox/releases/tag/v0.3.0)
using VSCode task. To setup VSCode, you need:

1. Open shortcuts window in VSCode (Ctrl+Shift+P, type "Preferences: Open Keyboard Shortcuts")
2. Find "Task: Run Test Tasks"
3. Set up preferred shortcut (I use Ctrl+Shift+T, like **T**esting, as Ctrl+Shift+B is **B**uild)
4. In project, press your shortcut and select "Run tests"