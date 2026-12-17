# UX403 Exercise 18: Create the Title Area of an Analytical List Page

## Objective

The **title area** of an Analytical List Page (ALP) gets a **KPI tag** *SBC* (*Sales by Customers*) that shows the total gross amount. Selecting the tag opens a KPI card with a column chart of the gross amount per customer.

In the course, this exercise extends the view `ZCDS_UX403_ALP_##` and the app from Ex16/Ex17. Here it is built as an **independent copy**: the Ex17 final state under new names, plus the Ex18 changes. Ex16 and Ex17 stay unchanged.

**State of this repository: finished (17.12.2026).** Backend, app, visual filter and KPI tag work; the app is deployed as BSP `ZUX403_ALPK` and tested in the sandbox. See [Status](#status) and [Reusable route](#reusable-route-from-ex18). See [Status](#status).

---

## Relation to the other UX403 repositories

- Exercises 05 to 13: `fiorielements-sadl`. Exercise 14: `ux403-ex14-object-page-chart`. Exercise 15: `ux403-ex15-overview-page`. Exercise 16: `ux403-ex16-ContentArea`.
- Exercise 17: `ux403-ex17-FilterArea` (visual filter). **This repository starts from its final state.**
- From Exercise 14 on, **each exercise has its own repository**, with its own ABAP package and its own app.

This repository is **independent**: no shared Git history, no submodule, no shared ABAP package. Useful conventions were **copied** (see [Conventions carried over](#conventions-carried-over)).

---

## System landscape

```text
 Office network                                      Other computers
 ┌──────────────────────────────────────┐   ┌──────────────────────────────┐
 │ ADT: CDS view, metadata extension    │   │ VS Code + Claude Code        │
 │ /IWFND/MAINT_SERVICE                 │   │ fiorielements-FE/            │
 │ VS Code: Fiori generator, live       │   │ mock data only               │
 │ preview, deploy ── company sandbox   │   │                              │
 │ abapGit (in the sandbox) ─┐          │   │                              │
 └───────────────────────────┼──────────┘   └──────────────┬───────────────┘
                             ▼                             │ git push/pull
                ┌──────────────────── GitHub ──────────────▼──┐
                │  src/ (abapGit)          fiorielements-FE/  │
                └─────────────────────────────────────────────┘
```

- **The company sandbox is the source of truth for `src/`.** Objects are created in ADT and serialized by abapGit. Never edit `src/` by hand.
- **Git is the source of truth for everything else** (`README.md`, `.abapgit.xml`, `fiorielements-FE/`).
- A computer **in the office network** reaches the sandbox directly: the app is generated, previewed live and deployed there. Other computers run the app with **mock data** only.
- IDES is not used for this exercise.

---

## Names

`##` from the course is replaced by `00`. The suffix `ALPK` (ALP + KPI) keeps the objects apart from Ex16 (`ALP`) and Ex17 (`ALPF`).

| Item | Name | Note |
|---|---|---|
| ABAP package | `ZCODE_GIT_UX403_EX18_ALPK` | linked to this repository with abapGit |
| CDS view (query) | `ZCDS_UX403_ALPK_00` | SQL view `ZCDSUX403ALPK00`, `@Analytics.query: true`, `@OData.publish: true` |
| Metadata extension | `ZCDS_UX403_ALPK_00_UI` | all `@UI.*` annotations |
| OData service | `ZCDS_UX403_ALPK_00_CDS` | generated on activation |
| Main entity | `ZCDS_UX403_ALPK_00` | entity type `ZCDS_UX403_ALPK_00Type` (generated) |
| Fiori Elements app | folder `fiorielements-FE/`, app ID `ztrainalpk.saleskpi` | confirmed 17.12.2026; fixed after generation |
| Deployment | BSP `ZUX403_ALPK`, package `$ZCODE_UX403_UI` | local package, never the abapGit package |

---

## Before Scaffolding

### In the company sandbox (office network)

- [x] **Ex17 works**, or at least Ex16 (the cube and the query pattern are then known to work).
- [x] **Names are free.** No `ZCDS_UX403_ALPK_00`, SQL view `ZCDSUX403ALPK00` or package `ZCODE_GIT_UX403_EX18_ALPK` existed (the package was then created in step 1).
- [x] **Gateway system alias** for the service registration (same as for Ex16/Ex17).
- [x] **SAPUI5 version** of the sandbox: 1.136 (Ex17 generated with `minUI5Version` 1.136.23).
- [x] **Local package `$ZCODE_UX403_UI`** exists (Ex17 deployed into it).

### On the working computer

- [x] Repository cloned, local Claude Code files in place, claude-git-guard installed.
- [x] Node.js 22.13 or newer (22.17.0); Fiori MCP and UI5 MCP servers registered for this folder (local scope is per folder).

---

## Pieces Needed

| Layer | Piece | Where |
|---|---|---|
| Backend | Query CDS view on the cube (Ex16/Ex17 state, new names) | sandbox → `src/` |
| Backend | Metadata extension: Ex17 annotations + KPI variants `KPISalesByCustomer`, chart `ChartKPISalesByCustomer`, data point on `GrossAmount` | sandbox → `src/` |
| Backend | OData service `ZCDS_UX403_ALPK_00_CDS`, registered as **local object** | sandbox only (not in Git) |
| Front end | Fiori Elements V2 ALP with the Ex17 visual filter | `fiorielements-FE/` |
| Front end | Model `kpi` and `keyPerformanceIndicators` in `manifest.json` | `fiorielements-FE/webapp/manifest.json` |

---

## Training Deviation

| Official exercise | This repository |
|---|---|
| Extends `ZCDS_UX403_ALP_##` and the project `alp.student##` | Independent copy: new view, service, package and app with the Ex17 final state, then the Ex18 changes |
| Course system, SAP Cloud Platform (now SAP BTP) trial and SAP Business Application Studio | Company sandbox; SAP Fiori tools in VS Code, connected directly (no destination) |
| UI annotations directly in the CDS view | `@UI.*` (including `@UI.dataPoint`) in a metadata extension. `@Analytics*`, `@EndUserText` and `@OData.publish` stay in the view. |
| Visual filter value lists from Ex17 in `annotation.xml` | Same (rebuilt for the new names) |
| Module name `alp.student##` | App ID `ztrainalpk.saleskpi` |

---

# Implementation Steps

## 1. Prepare the sandbox

1. Complete the checklist [Before Scaffolding](#before-scaffolding).
2. Create the package `ZCODE_GIT_UX403_EX18_ALPK`, of the same type as `ZCODE_GIT_UX403_EX16_ALP`. Use a neutral description.
3. In abapGit: **New Online** → URL of this repository, branch `main`, package `ZCODE_GIT_UX403_EX18_ALPK`.

## 2. CDS view `ZCDS_UX403_ALPK_00`

Same as the Ex16/Ex17 view; only names and label differ. Take over any fix made there (for example currency semantics) before activating.

**Route used in Ex18 (trial):** the view and the metadata extension (step 3) were written into `src/` from the Ex17 files, in abapGit format, and pushed to GitHub. In the sandbox: abapGit → this repository → **Pull** (creates and activates both objects; a transport request may be asked). **Then activate the view again in ADT (Ctrl+F3):** the abapGit activation does not generate the `@OData.publish` service (result 17.12.2026). The service files (`IWSV`, `IWMO`, `IWVB`, maybe `SUSH`) are not in the first version; they come with the push in step 6.

```abap
@AbapCatalog.sqlViewName: 'ZCDSUX403ALPK00'
@AbapCatalog.compiler.compareFilter: true
@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'UX403 ALP Title Area'
@Analytics.query: true
@Metadata.allowExtensions: true
@OData.publish: true

define view ZCDS_UX403_ALPK_00
  as select from SEPM_P_SalesOrderItemCube( P_DisplayCurrency: 'USD' )
{
      @EndUserText.label: 'Sales Order'
  key SalesOrder,
      @EndUserText.label: 'Sales Order Item'
  key SalesOrderItem,
      @EndUserText.label: 'Product'
      Product,
      @EndUserText.label: 'Product Category'
      ProductCategory,
      @EndUserText.label: 'Product Type'
      ProductType,
      @EndUserText.label: 'Customer'
      @AnalyticsDetails.query.display: #TEXT_KEY
      Customer,
      @EndUserText.label: 'Gross Amount'
      GrossAmountInDisplayCurrency as GrossAmount,
      DisplayCurrency              as Currency
}
```

Activate (Ctrl+F3). Activation generates the service `ZCDS_UX403_ALPK_00_CDS`.

## 3. Metadata extension `ZCDS_UX403_ALPK_00_UI`

Ex16 and Ex17 annotations plus the Ex18 additions (marked `// Ex18`).

```abap
@Metadata.layer: #CORE
@UI.selectionPresentationVariant: [ { qualifier:                    'Default',
                                      presentationVariantQualifier: 'Default',
                                      selectionVariantQualifier:    'Default' },
                                    // Ex18: KPI
                                    { qualifier:                    'KPISalesByCustomer',
                                      presentationVariantQualifier: 'KPISalesByCustomer',
                                      selectionVariantQualifier:    'KPISalesByCustomer' } ]
@UI.presentationVariant: [ { qualifier:      'Default',
                             visualizations: [ { type: #AS_CHART, qualifier: 'ChartDefault' } ] },
                           { qualifier:      'VisualFilter',
                             text:           'Filter: Sales by Product Category',
                             visualizations: [ { type: #AS_CHART, qualifier: 'ChartVFSalesByCategory' } ] },
                           // Ex18: KPI chart and data point
                           { qualifier:      'KPISalesByCustomer',
                             text:           'KPI: Sales by Customer',
                             visualizations: [ { type: #AS_CHART,     qualifier: 'ChartKPISalesByCustomer' },
                                               { type: #AS_DATAPOINT, qualifier: 'GrossAmount' } ] } ]
@UI.chart: [ { qualifier:           'ChartDefault',
               title:               'Sales by Customer',
               chartType:           #COLUMN,
               dimensions:          [ 'Customer', 'ProductCategory' ],
               measures:            [ 'GrossAmount' ],
               dimensionAttributes: [ { dimension: 'Customer',        role: #CATEGORY },
                                      { dimension: 'ProductCategory', role: #CATEGORY } ],
               measureAttributes:   [ { measure: 'GrossAmount', role: #AXIS_1, asDataPoint: false } ] },
             { qualifier:           'ChartVFSalesByCategory',
               title:               'Sales by Product Category',
               chartType:           #BAR,
               dimensions:          [ 'ProductCategory' ],
               measures:            [ 'GrossAmount' ],
               dimensionAttributes: [ { dimension: 'ProductCategory', role: #CATEGORY } ],
               measureAttributes:   [ { measure: 'GrossAmount', role: #AXIS_1, asDataPoint: false } ] },
             // Ex18: KPI card chart
             { qualifier:           'ChartKPISalesByCustomer',
               title:               'Sales by Customer',
               chartType:           #COLUMN,
               dimensions:          [ 'Customer' ],
               measures:            [ 'GrossAmount' ],
               dimensionAttributes: [ { dimension: 'Customer', role: #CATEGORY } ],
               measureAttributes:   [ { measure: 'GrossAmount', role: #AXIS_1 } ] } ]
@UI.selectionVariant: [ { qualifier: 'Default', text: 'Default' },
                        // Ex18: KPI
                        { qualifier: 'KPISalesByCustomer', text: 'KPI Sales by Customer' } ]
annotate view ZCDS_UX403_ALPK_00 with
{
  @UI.lineItem: [ { position: 10 } ]
  SalesOrder;

  @UI.lineItem: [ { position: 20 } ]
  SalesOrderItem;

  @UI.lineItem: [ { position: 30 } ]
  Product;

  @UI.lineItem:       [ { position: 40 } ]
  @UI.selectionField: [ { position: 10 } ]
  ProductCategory;

  @UI.lineItem: [ { position: 50 } ]
  Customer;

  @UI.lineItem:        [ { position: 60 } ]
  @UI.dataPoint.title: 'Sales by Customers'   // Ex18: data point of the KPI
  GrossAmount;

  @UI.hidden: true
  Currency;
}
```

| Course | Annotation | Used by |
|---|---|---|
| Ex16, Ex17 | content area, visual filter | unchanged |
| Task 1.3 | `@UI.selectionPresentationVariant` `KPISalesByCustomer` | KPI entry point (`qualifier` in `manifest.json`) |
| Task 1.4 | `@UI.presentationVariant` `KPISalesByCustomer`: chart + data point | KPI tag value and KPI card |
| Task 1.5 | `@UI.chart` `ChartKPISalesByCustomer`, column chart | KPI card chart |
| Task 1.6 | `@UI.selectionVariant` `KPISalesByCustomer` | KPI selection (empty) |
| Task 1.7 | `@UI.dataPoint.title` on `GrossAmount` | KPI title *Sales by Customers*, tag *SBC* |

Activate.

## 4. Register the OData service as a local object

1. `/IWFND/MAINT_SERVICE` → **Add Service** → system alias from the checklist → search `ZCDS_UX403_ALPK_00_CDS`.
2. In the package assignment, choose **Local Object** (`$TMP`). Decided 17.12.2026: `$TMP`, the repository stays **public** (as Ex17, unlike Ex16).

## 5. Verify the service

- `$metadata` of `/sap/opu/odata/sap/ZCDS_UX403_ALPK_00_CDS/` contains the entity set `ZCDS_UX403_ALPK_00` with aggregation metadata.
- `ZCDS_UX403_ALPK_00_CDS_VAN` additionally contains `UI.SelectionPresentationVariant#KPISalesByCustomer`, `UI.PresentationVariant#KPISalesByCustomer`, `UI.Chart#ChartKPISalesByCustomer`, `UI.SelectionVariant#KPISalesByCustomer` and `UI.DataPoint#GrossAmount` with title *Sales by Customers*.
- If the old state is returned, clear the caches (`/IWFND/CACHE_CLEANUP`, `/IWBEP/CACHE_CLEANUP`).
- **Result 17.12.2026:** `$metadata` checked with `fiori-mcp` `download_odata_service_metadata`: entity set `ZCDS_UX403_ALPK_00` with `sap:semantics="aggregate"`, 7 dimensions, 1 measure (`GrossAmount`). The tool downloads only `$metadata`, not the `_VAN` annotation document; the KPI annotations are checked in the annotation file the generator downloads in step 7 (`webapp/localService/`). Checked after step 7: `ZCDS_UX403_ALPK_00_CDS_VAN.xml` contains all five KPI annotations, `UI.DataPoint#GrossAmount` with title *Sales by Customers*.

## 6. Push the backend with abapGit

Commit e.g. `Ex18: ALP title area view and metadata extension`, push to `main`. Expected: package, one DDLS, one DDLX, `IWSV`, `IWMO`, `IWVB`, maybe one `SUSH` (check its content). **Not expected:** `SICF`, `IWSG`.

## 7. Generate the Fiori Elements app (office network)

Same generator values as Ex16/Ex17, with the new names:

| Generator step | Value |
|---|---|
| Template | Analytical List Page (OData V2) |
| Service / main entity | `ZCDS_UX403_ALPK_00_CDS` / `ZCDS_UX403_ALPK_00` |
| Qualifier | `Default` |
| Table type / multi select / auto hide / smart variant management | Analytical / No / Yes / No |
| Module / namespace | `saleskpi` / `ztrainalpk` (confirmed) |
| Title / description | `UX403 ALP Title Area` / `UX403 ALP Title Area.` |
| SAPUI5 version | as the sandbox |
| Deployment / FLP config | not added |

**Check the floorplan right after generation** (Ex17: generator 1.20.4 produced a List Report instead of an ALP):

- `sap.app.sourceTemplate.id` in `manifest.json` must end in `:alp` (`@sap/generator-fiori:alp`), not `:lrop`.
- Compare the page block in `sap.ui.generic.app` with the Ex17 `manifest.json`: `sap.suite.ui.generic.template.AnalyticalListPage`, `tableType` `AnalyticalTable`, qualifier `Default`, auto hide, no smart variant management, single select. If it is a List Report, set the block as in Ex17 instead of regenerating, and adjust the template name in `.appGenInfo.json` and the app `README.md`.

**Result 17.12.2026:** generated with `fiori-mcp` `generate_fiori_app_odata` (floorplan `FE_ALP`, name `saleskpi`, namespace `ztrainalpk`, UI5 1.136.23, no generated annotations), folder renamed to `fiorielements-FE/`. The floorplan was correct (`…:alp`), but this generator run differs from the Ex16/Ex17 one: it writes a real FLP sandbox (`webapp/test/flpSandbox.html` and three helper files) and points the npm scripts and `ui5*.yaml` to it, writes the real host and client into `ui5*.yaml`, `.appGenInfo.json` and the app `README.md`, and leaves out the ALP page settings (`qualifier`, `autoHide`, `smartVariantManagement`, `multiSelect`). Aligned with Ex17: config files copied from Ex17 with the new names (`package.json`, `.gitignore`, `.nvmrc`, `ui5*.yaml`, `ui5-deploy.yaml`, the two personal files), `webapp/test/` removed (the preview uses the virtual `test/flp.html` again), page settings added; afterwards `manifest.json` differs from Ex17 only in names and `toolsId`. `npm install`; `run_manifest_validation` valid; `run_ui5_linter` only `no-outdated-manifest-version` (accepted).

Clean-up as in Ex16/Ex17: folder `fiorielements-FE/`, placeholders for host and client in `ui5*.yaml`, relative URLs in `.appGenInfo.json` and the app `README.md`, `.nvmrc` (`22`), `*.personal.yaml` in the app `.gitignore`, npm scripts `start-personal`, `deploy`, `deploy-test`, `undeploy` with `ui5-deploy.personal.yaml` (copy from Ex17), `run_manifest_validation`, `run_ui5_linter`.

## 8. Visual filter from Ex17

Rebuild the two `Common.ValueList` annotations of Ex17 (steps 8 and 9 there) for `ZCDS_UX403_ALPK_00Type/ProductCategory` with collection path `ZCDS_UX403_ALPK_00`.

Expect a **hand edit**: in Ex17 `fiori-mcp` `list_functionality` offered nothing for `Common.ValueList` on this OData V2 ALP. Check it again briefly; otherwise copy the block from the Ex17 `webapp/annotations/annotation.xml`, change the names, keep the generated namespace alias, check it against `search_docs` and run `run_manifest_validation` and `run_ui5_linter`.

**Result 17.12.2026:** `list_functionality` again offered nothing for `Common.ValueList`. `search_docs` (*Enhancing ValueList Annotations with PresentationVariantQualifier to Enable Visual Filters*) confirms the Ex17 approach. The Ex17 `annotation.xml` was taken over with the new names (the rest of the file is identical to the generated one); well-formed, `run_manifest_validation` valid, `run_ui5_linter` only the accepted finding.

**Test:** content area and visual filter work as in Ex17; no KPI yet. With `start-mock` or `start-personal` running, annotation changes show up after a browser reload (no restart).

## 9. KPI model and `keyPerformanceIndicators` in `manifest.json`

First check whether the Fiori MCP server offers a KPI function (`list_functionality` → `get_functionality_details`). In Ex17 it offered only general manifest settings and V4 building blocks, so expect **hand edits** in `manifest.json`: check the settings against `search_docs` (ALP KPI tags), then validate.

1. In `sap.ui5` → `models`, copy the default model `""` and name the copy `kpi`. Course figure:

   ```json
   "kpi": {
       "dataSource": "mainService",
       "preload": true,
       "settings": {
           "defaultBindingMode": "TwoWay",
           "defaultCountMode": "Inline",
           "refreshAfterChange": false,
           "metadataUrlParams": {
               "sap-value-list": "none"
           }
       }
   }
   ```

   Take the settings from the generated default model, not from the figure, if they differ.

2. In the settings of the page `AnalyticalListPage|ZCDS_UX403_ALPK_00` add:

   ```json
   "keyPerformanceIndicators": {
       "SalesByCustomer": {
           "model": "kpi",
           "entitySet": "ZCDS_UX403_ALPK_00",
           "qualifier": "KPISalesByCustomer"
       }
   }
   ```

Run `run_manifest_validation` and `run_ui5_linter`.

**Result 17.12.2026:** `list_functionality` has no `keyPerformanceIndicators` setting. `search_docs` (*Creating Key Performance Indicator (KPI) Tags*, *Configuring the Title Area*) confirms the OData V2 entry `{ model, entitySet, qualifier }` in the ALP page settings, and that without `UI.KPI` the ALP uses the `UI.SelectionPresentationVariant` with the same qualifier. The generated default model has exactly the settings of the course figure, so `kpi` is a 1:1 copy. Both changes made by hand; `run_manifest_validation` valid, `run_ui5_linter` only the accepted finding.

## 10. Test the app

Live preview (`start-personal`) is the reference; mock data does not aggregate. `manifest.json` changes show up after a browser reload while the server runs.

1. The title area shows the KPI tag *SBC* with the total gross amount (course: *203.3K USD*).
2. Select the tag: the KPI card *Sales by Customers* opens with the total and the column chart *Sales by Customer | USD*.
3. Visual filter and content area still work as in Ex17.

## 11. Deploy to the company sandbox

| Item | Value |
|---|---|
| BSP application | `ZUX403_ALPK` → `/sap/bc/ui5_ui5/sap/zux403_alpk/` |
| Package | `$ZCODE_UX403_UI` (local, **not** the abapGit package); no transport |
| Config | `ui5-deploy.yaml` (tracked, placeholders); real host and client in the untracked `ui5-deploy.personal.yaml` (as in Ex17) |

1. Create `ui5-deploy.personal.yaml` from `ui5-deploy.yaml`, with the real values. The backend URL is the `url:` under `backend:` in `ui5.personal.yaml`, **not** the first `url:` (`https://ui5.sap.com`).
2. **Dry run first.** In your own terminal: `npm.cmd run deploy-test`, check the summary **including the target host**, then `npm.cmd run deploy`.
3. From a non-interactive shell (Claude Code), `fiori deploy` waits for a confirmation it cannot get. Build, then deploy with `--yes`:

   ```sh
   npm run build
   npx fiori deploy --config ui5-deploy.personal.yaml --testMode true --yes   # dry run, check the target host
   npx fiori deploy --config ui5-deploy.personal.yaml --yes                   # real deploy
   ```

4. Test `/sap/bc/ui5_ui5/sap/zux403_alpk/index.html` in the sandbox.

## Continue on another computer

- **Git** has everything except personal values: clone or `git pull`, then `npm ci` in `fiorielements-FE/` (Node ≥ 22.13, see `.nvmrc`).
- **Recreate the untracked files:** `ui5.personal.yaml` and `ui5-deploy.personal.yaml`.
- **Mock preview** works everywhere: `npm run start-mock`. Live preview and deploy need the office network.

---

## Reusable Route (from Ex18)

The route used here, for the next exercises:

1. **Backend source into `src/`** in abapGit format (`.ddls.asddls`, `.ddls.xml` with BOM, `.ddls.baseinfo`, `.ddlx.asddlxs`, `.ddlx.xml`), taken from a tested predecessor; no service files. Commit and push.
2. **Sandbox:** abapGit **Pull**, then **reactivate the view in ADT** (the pull does not generate the `@OData.publish` service), register the service in `$TMP`, abapGit push (service files come back).
3. **Metadata:** `fiori-mcp` `list_sap_systems` and `download_odata_service_metadata` (with the user's OK).
4. **App:** `generate_fiori_app_odata`, folder renamed to `fiorielements-FE/`; check the floorplan; align config files, npm scripts and page settings with the predecessor app; remove `webapp/test/`; no host or client in tracked files; `npm install`.
5. **Extensions:** `list_functionality` first; otherwise hand edits checked with `search_docs`; then `run_manifest_validation` and `run_ui5_linter`.
6. **Test** live (`start-personal`), **deploy** dry run (check the target), deploy, test in the sandbox.

---

## Conventions Carried Over

| From Ex16/Ex17 | Here |
|---|---|
| SAP system is the source of truth for `src/`; never edit it by hand | same |
| `.abapgit.xml`: starting folder `/src/`, folder logic `PREFIX`, language `E` | copied, name changed |
| `*.pdf`, OS files, `*.personal.yaml`, `.vscode/` ignored | same `.gitignore` |
| Front end in `fiorielements-FE/`; placeholders in `ui5*.yaml`, real values in `*.personal.yaml` | same |
| `@UI.*` in metadata extensions, data and analytics annotations in the view; visual filter value lists local | same |
| Service registration as local object; deployment into `$ZCODE_UX403_UI` | same, BSP `ZUX403_ALPK` |
| README as status record; commit messages prefixed, e.g. `Ex18: …` | same |
| No system IDs, clients, user or host names in Git; Claude Code files local only | same |

One exercise per repository, so `main` is enough.

---

## Open Assumptions

- **Ex16/Ex17 findings.** All open assumptions of Ex16 and Ex17 apply here too. Take over whatever they resolved.
- **`@UI.dataPoint` in the metadata extension.** Expected to be allowed; if ADT rejects it, move it into the view.
- ~~**Data point qualifier.**~~ Resolved 17.12.2026 (`UI.DataPoint#GrossAmount` generated). It was expected that `@UI.dataPoint` without a qualifier produces `#GrossAmount` (qualifier = field name).
- ~~**KPI model settings.**~~ Resolved 17.12.2026: the generated default model has the same settings as the course figure.
- **Mock mode.** Without aggregation the KPI value in mock mode is not the real total. Live preview is the reference.

---

## Course Errata

- None found so far. Task 2.1 still says *SAP Cloud Platform trial*; the current name is SAP BTP trial.
- Note: the KPI tag shows *SBC*, the initials of the data point title *Sales by Customers*; the course does not say where the abbreviation comes from. The SAP documentation does (*Creating KPI Tags*): one word → first three letters, two words → first letter of each, three or more → first letters of the first three words.

---

## Status

**Exercise finished (17.12.2026)**

- ✅ repository created; conventions, `.abapgit.xml` and `.gitignore` copied from Ex16
- ✅ Claude Code files protected by local Git hooks
- ✅ backend source prepared (steps 2–3) and manifest changes prepared (step 9)
- ✅ lessons from Ex16 and Ex17 carried over (17.12.2026)
- ✅ names and app ID confirmed (17.12.2026)
- ✅ checklist *Before Scaffolding* completed (17.12.2026)
- ✅ package created and linked with abapGit (initial push 17.12.2026)
- ✅ view and metadata extension written to `src/` from Ex17 for an abapGit pull (17.12.2026)
- ✅ abapGit pull; view reactivated in ADT, service generated and registered in `$TMP`; service objects pushed (17.12.2026)
- ✅ backend objects created and activated (company sandbox; by the abapGit pull and reactivation above, 17.12.2026)
- ✅ service registered as local object and verified (17.12.2026)
- ✅ backend pushed with abapGit (service objects, 17.12.2026)
- ✅ Fiori Elements app generated, cleaned and validated (17.12.2026)
- ✅ visual filter rebuilt and KPI added, validated (17.12.2026)
- ✅ visual filter and KPI tag tested live (17.12.2026)
- ✅ deployed to the sandbox (17.12.2026): dry run without problems, then BSP `ZUX403_ALPK` created in `$ZCODE_UX403_UI`, application index updated
- ✅ tested in the sandbox (17.12.2026)

---

## Lessons Learned

*To be filled in during the exercise.* Carried over from Ex15, Ex16 and Ex17:

- **npm scripts** run only inside `fiorielements-FE/`; the repository root has no `package.json`.
- **Stale `sap-iapp-state` links** cause *"Could not parse navigation variant from URL"*; open the app without the state parameter.
- **Deploy target:** the backend is the `url:` under `backend:`; check the target host in the `deploy-test` summary.
- **PowerShell may block `npm`** on Windows (*npm.ps1 is not digitally signed*, execution policy): call `npm.cmd` instead, e.g. `npm.cmd run start-mock`. Don't loosen the execution policy.
- **Generator 1.20.4 (OData V2 ALP, Ex16):** no `webapp/test/` folder (the scripts open the virtual `test/flp.html#app-preview`); `.vscode/launch.json` is written into the repository root; the app `.gitignore` lacks `*.personal.yaml`. Add `start-personal` and the deploy scripts with `ui5-deploy.personal.yaml`.
- **`ui5lint` asks for manifest version 2** (`no-outdated-manifest-version`): accepted in Ex15 and Ex16 for OData V2 Fiori Elements apps; no `ui5lint --fix`.
- **abapGit staging (Ex16):** if the service registration lands in the abapGit package, `SICF`, `IWSG` and a second `SUSH` are pushed, and the `SICF` file name contains system ID and client. Check the staging list before the first push and decide: `$TMP` (repository stays public) or keep it in the transport (repository private, as Ex16).
- **Empty ALP filter area (Ex16):** without `@UI.selectionField` or a visual filter the filter bar only shows *Adapt Filters* / *Go*.
- **Wrong floorplan from the generator (Ex17):** generator 1.20.4 produced a *List Report Page V2* (`sap.suite.ui.generic.template.ListReport`, `ResponsiveTable`, `@sap/generator-fiori:lrop`) instead of an ALP. Check that `sourceTemplate.id` ends in `:alp` right after generation and compare the page block with the Ex17 `manifest.json` (step 7).
- **MCP manifest settings (Ex18):** `list_functionality` does offer the ALP page settings `table.qualifier`, `autoHide`, `multiSelect` and `filterBar.smartVariantManagement`; next time set them through `get_functionality_details` / `execute_functionality` instead of by hand (step 7).
- **No MCP function for value lists or KPIs (Ex17):** for this OData V2 ALP, `fiori-mcp` `list_functionality` offers only manifest settings and V4 building blocks: nothing for `Common.ValueList` and no `keyPerformanceIndicators` setting. Expect hand edits in `annotation.xml` and `manifest.json`, checked against `search_docs` and validated with `run_manifest_validation` and `run_ui5_linter` (steps 8 and 9).
- **Live reload (Ex17):** with `start-mock` or `start-personal` running, changes to `annotation.xml` and `manifest.json` show up in the browser without a restart.
- **Backend via abapGit pull (Ex18, 17.12.2026):** DDLS/DDLX written from the Ex17 files in abapGit format were pulled without differences (the next abapGit push changed none of them). The pull activated the view **with a warning** and **without generating the `@OData.publish` service**; reactivating the view in ADT generated it. Afterwards the service registration in `/IWFND/MAINT_SERVICE` (`$TMP`) and the abapGit push work as usual (`IWSV`, `IWMO`, `IWVB`, one `SUSH` with `S_SERVICE` defaults only; no `SICF`/`IWSG`).
- **Activation warning** *Literal for P_DISPLAYCURRENCY: Type/length/dec. incompatible for parameter passing to view SEPM_P_SALESORDERITEMCUBE*: the text literal `'USD'` (CHAR 3) is converted to the CUKY parameter. Same source as Ex16/Ex17, so considered harmless; not the reason for the missing service.
- **Generator via `fiori-mcp` (Ex18, 17.12.2026):** `generate_fiori_app_odata` has no fields for qualifier, table settings, auto hide or smart variant management, and it writes a real FLP sandbox under `webapp/test/` plus real host and client into the tracked files. Align with the predecessor app right after generation (step 7). It also downloads the `_VAN` annotation document, which `download_odata_service_metadata` does not.
- **Data point qualifier:** `@UI.dataPoint` on `GrossAmount` without an explicit qualifier produced `UI.DataPoint#GrossAmount` (open assumption resolved).
- **Deploy (Ex17):** dry run first and check the target host. `fiori deploy` waits for a confirmation that a non-interactive shell cannot give: `npx fiori deploy --config ui5-deploy.personal.yaml [--testMode true] --yes` runs through (build first; the npm scripts do that). `ui5-deploy.yaml` holds placeholders, `ui5-deploy.personal.yaml` the real values and is ignored (step 11).

**Added from Ex20 (`ux403-ex20-ExtendOverviewPage`, Overview Page, 17.12.2026).** Not needed for this ALP; kept here for the next exercises. Details in the Ex20 README, steps 7, 10 and 11.

- **OVP without global filter entity set:** `generate_fiori_app_odata` with `FE_OVP` writes `sap.ovp.globalFilterModel` but no `globalFilterEntitySet`; without it the SmartFilterBar has no entity. Add the main entity set after generation (not a value-help entity, Ex15).
- **MCP functions for OVP:** `list_functionality` offers only the global `sap.ovp` settings; no functions for cards or custom filters. Cards, custom filter and custom card are hand edits checked against `search_docs`.
- **OVP custom filter in live mode:** the SmartFilterBar fires `filterChange` and the live search only for its own fields. A custom control in `SmartFilterBarControlConfigurationExtension` needs a `change` handler that calls `fireFilterChange()` and `search()` on the filter bar; otherwise `getCustomFilters` is not applied and the cards ignore it (no *Go* button with `enableLiveFilter`).
- **OVP custom card and filters:** the overview page adds global and custom filters only to card reads with `custom: {_requestFrom: 'ovp_internal'}` (as the standard cards do); `setRelevantFilters` receives only the SmartFilterBar filters, not `getCustomFilters`. The parameter is OVP-internal: check it after UI5 upgrades.
- **Texts in OVP cards:** inside a card view the app texts are model `@i18n`, not `i18n` (`{@i18n>card01_title}`).
- **Reading the UI5 sources:** where course, documentation and behaviour disagree, the `-dbg.js` sources of the exact version on the public UI5 CDN (e.g. `https://ui5.sap.com/1.136.23/resources/…`) settle it.

---

## Source

Exercise content based on *UX403, Unit 7, Solution 18: Create the Title Area of an Analytical List Page*. The course material is not part of this repository.
