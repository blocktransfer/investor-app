# Investor App baseline audit — 2026-12-20

Read-only audit of `/Users/windsor/GitHub/blocktransfer/investor-app`. No tracked files, index entries, branches, commits, or remote repository/design contents were changed. At initial and intermediate checks, `.DS_Store` was the sole untracked item. At final verification it was absent and Git status was clean. No audit command read, wrote, or deleted it; the cause of its disappearance is unverified. It was not recreated. No software was installed, no real data/accounts were used, and no orders, payments, votes, or external submissions were made.

Generated test/build artifacts are confined to `/var/folders/n6/hvc9v1bj2sndhjm74r701c5w0000gn/T/investor-baseline-n0dc4xdl`. This is a temporary directory, not a repository change.

## Outcome and evidence limits

The application is an offline synthetic demonstration, not an implemented investor-account service. Its current Trade-tab confirmation gate and Profile tab targets work under widget tests. PR #10's compact Portfolio fix passes the existing regression tests and additional headless captures. Several reachable asset-detail controls remain broken or unfinished.

Evidence levels:
- **Verified remote metadata:** current GitHub main and PR merges.
- **Verified source:** actual transitive app imports, widgets, callbacks, data sources, and routing.
- **Executed:** 19 existing widget/navigation tests; five runtime probes; six viewport captures; additional Sell/cancellation and compact-sheet checks; locked offline dependency resolution and release web build.
- **Observed Figma:** signed-in Brave, page “Our Flutter App,” ten selected design frames and the six Account Type button destinations. Screenshots are in this conversation's browser tool evidence.
- **Not established:** full pixel parity, real backend contracts, native Android/iOS execution, deployed browser end-to-end behavior, full CI workflow, or wallet/custody security. Separate seed-module files/tests and old unreachable onboarding files were not inspected or executed.

## Baseline and PR ancestry

`git ls-remote https://github.com/blocktransfer/investor-app.git refs/heads/main` returned `cd4becb836b78f8c3353a4f366d6fc7bd339b66a`. Local HEAD, main, and origin/main match. Each merge SHA below passed `git merge-base --is-ancestor <SHA> HEAD` with exit 0.

| PR | Title | GitHub state | Merge SHA |
|---|---|---|---|
| [#3](https://github.com/blocktransfer/investor-app/pull/3) | Build and test the offline Flutter investor demo | closed; merged=true | `f5fbce244138dd45ce580de3948777aa75cb79e9` |
| [#4](https://github.com/blocktransfer/investor-app/pull/4) | 🎨 Add the investor onboarding preview | closed; merged=true | `ddc47b5eaf21463df1586dd6a1ca94c74012de75` |
| [#5](https://github.com/blocktransfer/investor-app/pull/5) | 🎨 Add onboarding choices | closed; merged=true | `e62dffa641accc658e99dad94ed737f89c3ccc89` |
| [#6](https://github.com/blocktransfer/investor-app/pull/6) | 🔐 Add local 18-word Stellar seed primitives | closed; merged=true | `42772eaa3720314028f900fd6e516f4704a88a62` |
| [#7](https://github.com/blocktransfer/investor-app/pull/7) | 🎨 Match the account type picker | closed; merged=true | `d5f80b82474b75ad522e9300f8c473e53ae9faa7` |
| [#8](https://github.com/blocktransfer/investor-app/pull/8) | 🔩 Connect demo trade drafts to Notifications | closed; merged=true | `d4e99ea888a1faf8b8e8240872e39b8cbf24327f` |
| [#9](https://github.com/blocktransfer/investor-app/pull/9) | 🎨 Connect the demo Profile to account activity | closed; merged=true | `cb5c7194c509db4c68f2b32c61017913412cfcd5` |
| [#10](https://github.com/blocktransfer/investor-app/pull/10) | 🦟 Fit Portfolio holdings on compact screens | closed; merged=true | `cd4becb836b78f8c3353a4f366d6fc7bd339b66a` |

PR metadata was read through GitHub `get_pr_info`, repository `blocktransfer/investor-app`, PR numbers 3–10. PR description claims about earlier testing were not substituted for current execution. No local-backend-generated commits were used as evidence.

Read both [root README](/Users/windsor/GitHub/blocktransfer/investor-app/README.md:1) and [Flutter README](/Users/windsor/GitHub/blocktransfer/investor-app/investor_mobile_app_ui/README.md:1). The former states intended product services; the latter explicitly describes the offline demo.

## Reachable shell and onboarding

[lib/main.dart:7](/Users/windsor/GitHub/blocktransfer/investor-app/investor_mobile_app_ui/lib/main.dart:7) runs MyApp; lines 16–25 create MaterialApp with Welcome and push BlockTransferParentView through an injected openDemo callback. There are no named routes or router configuration here.

[lib/views/onboarding/welcome.dart:24](/Users/windsor/GitHub/blocktransfer/investor-app/investor_mobile_app_ui/lib/views/onboarding/welcome.dart:24) pushes MaterialPageRoute for each step. Welcome offers new-wallet preview, existing-wallet gate, and direct demo entry at lines 40–50. The current picker is private `_AccountType` **inside welcome.dart**, not the similarly named legacy `new_user/account_type.dart`.

| Account type | Actual reachable path after Welcome → Preview a new wallet | States/back/gaps |
|---|---|---|
| Individual | _AccountType → _ageStep → _citizenshipStep → _AccountPreview → demo shell | No age selection disables Continue. Adult advances; under-18 or Prefer not to answer reaches a stop preview. Citizenship remains fictional. |
| Joint | Same age/citizenship steps → Joint preview → demo shell | No joint-party count, co-owner identities, or joint-account intake. |
| Minor | _AccountType → Minor preview → demo shell | Bypasses age questions; no guardian/custodial setup. Back returns to picker. |
| Trust | Age → citizenship → _trustStep → Trust preview → demo shell | Required fictional trust choice; no documents, trustee intake, or service handoff. |
| Company | _AccountType → _CompanyVerification | Informational unavailable state. Only return to account types; no collection or demo-entry button on this screen. |
| Other | Same _CompanyVerification with Other description | Same unavailable state and return. |

Sources: [six account kinds](/Users/windsor/GitHub/blocktransfer/investor-app/investor_mobile_app_ui/lib/views/onboarding/welcome.dart:10), [dispatch](/Users/windsor/GitHub/blocktransfer/investor-app/investor_mobile_app_ui/lib/views/onboarding/welcome.dart:152), [age/citizenship/trust branches](/Users/windsor/GitHub/blocktransfer/investor-app/investor_mobile_app_ui/lib/views/onboarding/welcome.dart:210), [selection state and disabled Continue](/Users/windsor/GitHub/blocktransfer/investor-app/investor_mobile_app_ui/lib/views/onboarding/welcome.dart:265), [account preview](/Users/windsor/GitHub/blocktransfer/investor-app/investor_mobile_app_ui/lib/views/onboarding/welcome.dart:301), [Company/Other stop](/Users/windsor/GitHub/blocktransfer/investor-app/investor_mobile_app_ui/lib/views/onboarding/welcome.dart:349).

Back pops one route, preserving the underlying _Question state's selection. A popped question is recreated on a fresh forward journey. Even age-blocked previews can open the synthetic portfolio; this is not an eligibility decision or a live-account bypass. Account kind/answers are not passed into the wallet shell, whose profile is always generic demo data.

Existing wallet → [_ExistingWallet](/Users/windsor/GitHub/blocktransfer/investor-app/investor_mobile_app_ui/lib/views/onboarding/welcome.dart:375) is an explicit unavailable screen, without credential/recovery inputs. It can return to Welcome or open the demo.

Subsequent production onboarding from the root README—Persona, existing-share intake, custody setup, Plaid, initial deposit—is not reachable. Legacy file names do not establish implementation: the transitive import closure from main contains 17 Dart files, all in main, welcome, demo, util, and wallet views; it does not reach those legacy screens or seed_wallet.

## Wallet routes and state

[lib/views/wallet/block_transfer_parent_view.dart:23](/Users/windsor/GitHub/blocktransfer/investor-app/investor_mobile_app_ui/lib/views/wallet/block_transfer_parent_view.dart:23) owns the tab index, PageController, and in-memory draft list. Tabs are 0 Portfolio, 1 Discover, 2 Trade, 3 Notifications, 4 Profile (lines 66–109). PageView disables user swiping (line 87). Switching tabs animates the existing PageView, not a Navigator push.

| Surface | Reachable path/widget | Verified states and gaps |
|---|---|---|
| Portfolio | Demo entry → tab 0 → PortfolioView | Synthetic chart/holding; direct synchronous read in initState. Hard-coded welcome/balance/gain are independent of the injected snapshot. Empty holdings render no rows or empty-holdings explanation. |
| Discover | Tab 1 → DiscoverView | Only a “Discover” heading. No search, catalog, indices, asset link, loading, empty-result, or service-error UI. |
| Asset details | Portfolio holding row → StockCard → AssetView | Asset name, snapshot price history and paired book rows, Trade button. No AppBar/back button or wallet tab bar on this pushed route. System pop works. |
| Asset Trade sheet | AssetView → Trade → slideTradeSheet | Separate unfinished input sheet; shared controller, inert Buy/Sell text, no-op submit, empty-delete RangeError. Default modal dismissal/system back can close it. It never creates a Notifications draft. |
| Trade tab | Tab 2 → TradeView → Create demo draft | Fixed AQUA instrument; dialog with Buy/Sell, quantity, limit, Cancel, and Save demo draft. No real order submission. |
| Notifications | Tab 3 → NotificationView | Empty text, newest-first draft cards, Go to Trade. No support control or trade/dividend/voting/tax activity model. |
| Profile/details | Tab 4 → ProfileView → _DemoAccountDetails | Informational synthetic account and unavailable services. AppBar Back returns to Profile. No editable settings. |
| Shell exit/restart | System pop from shell → prior entry/preview; re-enter → fresh shell | Confirmed drafts survive tab changes but disappear when shell is popped and reopened, as well as on app recreation. Direct demo entry returns to Welcome; onboarding entry returns to its prior preview. |

References: [lib/views/wallet/portfolio.dart:32](/Users/windsor/GitHub/blocktransfer/investor-app/investor_mobile_app_ui/lib/views/wallet/portfolio.dart:32), [lib/views/wallet/portfolio.dart:100](/Users/windsor/GitHub/blocktransfer/investor-app/investor_mobile_app_ui/lib/views/wallet/portfolio.dart:100), [lib/views/wallet/portfolio.dart:140](/Users/windsor/GitHub/blocktransfer/investor-app/investor_mobile_app_ui/lib/views/wallet/portfolio.dart:140), [lib/views/wallet/discover.dart:13](/Users/windsor/GitHub/blocktransfer/investor-app/investor_mobile_app_ui/lib/views/wallet/discover.dart:13), [lib/util/stockcard.dart:15](/Users/windsor/GitHub/blocktransfer/investor-app/investor_mobile_app_ui/lib/util/stockcard.dart:15), [lib/views/wallet/assetview.dart:41](/Users/windsor/GitHub/blocktransfer/investor-app/investor_mobile_app_ui/lib/views/wallet/assetview.dart:41), [lib/views/wallet/assetview.dart:265](/Users/windsor/GitHub/blocktransfer/investor-app/investor_mobile_app_ui/lib/views/wallet/assetview.dart:265), [lib/views/wallet/notification.dart:21](/Users/windsor/GitHub/blocktransfer/investor-app/investor_mobile_app_ui/lib/views/wallet/notification.dart:21), [lib/views/wallet/profile.dart:31](/Users/windsor/GitHub/blocktransfer/investor-app/investor_mobile_app_ui/lib/views/wallet/profile.dart:31).

### Trade confirmation gate and Profile targets

[lib/views/wallet/trade.dart:17](/Users/windsor/GitHub/blocktransfer/investor-app/investor_mobile_app_ui/lib/views/wallet/trade.dart:17) defines _review:
1. The dialog starts with no quantity/limit and Buy selected.
2. Validation accepts positive decimal strings with at most 12 integer digits and seven decimal places; rejects zero, negatives, exponent notation, excessive precision and overlong integer parts (lines 20–26).
3. Only the explicit **Save demo draft** action validates, saves the form, and pops a non-null draft string (lines 63–70).
4. Cancel pops without a result (line 60). System Back or outside dismissal likewise produces no saved draft.
5. The only onSave invocation is guarded by `mounted && draft != null` (line 75).
6. The parent inserts the draft, caps the list at 50, and navigates to tab 3 (parent lines 95–104).

Runtime tests exercised invalid entries, valid cancellation, system Back, outside dismissal, Buy save, Sell save, and tab persistence. This establishes an explicit draft-save gate; there is no separate order-review/signing/submission service.

Profile “Portfolio overview” calls onOpenPortfolio at [lib/views/wallet/profile.dart:44](/Users/windsor/GitHub/blocktransfer/investor-app/investor_mobile_app_ui/lib/views/wallet/profile.dart:44); “Account activity” calls onOpenActivity at line 50. Parent lines 106–109 route these to **0 Portfolio** and **3 Notifications**, respectively. Existing tests and the extra activity-persistence probe verify the resulting destinations.

## Independently reproducible defects and gaps

1. **Empty delete throws RangeError.** Welcome → Open demo portfolio → DEMO holding → Trade → press keypad backspace with empty input. [lib/views/wallet/assetview.dart:348](/Users/windsor/GitHub/blocktransfer/investor-app/investor_mobile_app_ui/lib/views/wallet/assetview.dart:348) calls substring(0, length - 1) without an empty guard; [lib/util/num_pad.dart:107](/Users/windsor/GitHub/blocktransfer/investor-app/investor_mobile_app_ui/lib/util/num_pad.dart:107) invokes it. Reproduced at 420×1200 in the audit probe.
2. **Unequal order-book sides throw or silently omit rows.** Inject a synthetic snapshot with one ask and zero bids, then open the holding. [lib/views/wallet/assetview.dart:169](/Users/windsor/GitHub/blocktransfer/investor-app/investor_mobile_app_ui/lib/views/wallet/assetview.dart:169) counts asks but line 191 indexes bids using the same index. The probe reproduced RangeError. If bids outnumber asks, excess bids are never rendered.
3. **Asset sheet fields are coupled and submission is inert.** “At” and “For” both use _myController ([lib/views/wallet/assetview.dart:307](/Users/windsor/GitHub/blocktransfer/investor-app/investor_mobile_app_ui/lib/views/wallet/assetview.dart:307) and line 330). Entering 7 in one updates both; the done callback at line 355 contains only a comment. Buy/Sell are Text widgets (lines 284–295). Runtime confirmed shared values and no submission/navigation.
4. **No visible return control from asset details.** The pushed AssetView has neither AppBar nor BackButton ([lib/views/wallet/assetview.dart:63](/Users/windsor/GitHub/blocktransfer/investor-app/investor_mobile_app_ui/lib/views/wallet/assetview.dart:63)). Widget probe confirms this, while simulated system Back successfully closes the sheet and asset route. Actual browser-back behavior was not tested.
5. **Snapshot failures have no application error/retry state.** Portfolio calls prices()/holdings() synchronously without catch ([lib/views/wallet/portfolio.dart:32](/Users/windsor/GitHub/blocktransfer/investor-app/investor_mobile_app_ui/lib/views/wallet/portfolio.dart:32)). A synthetic throwing snapshot reproduced an unhandled StateError. _isLoading is synchronously cleared before first normal build. AssetView also reads synchronously and initializes loading=false.
6. **Empty/missing data can look like a funded portfolio.** Empty holdings/prices remove rows and show “No demo price history,” but the hard-coded $1,281,450.34 balance remains. Confirmed with EmptyMarket. AssetView with empty prices would keep default 0.0; source-only finding. No empty order-book message exists.
7. **Discover and production services are absent**, not merely disconnected live providers. See service matrix below.
8. **Holding icon is a dead nested button.** StockCard's row opens details but its ElevatedButton has an empty onPressed ([lib/util/stockcard.dart:34](/Users/windsor/GitHub/blocktransfer/investor-app/investor_mobile_app_ui/lib/util/stockcard.dart:34)). This is source-confirmed; icon-specific pointer behavior was not separately executed.
9. **Price presentation/data identity gaps.** AssetView always prefixes change with “+ $” even for falling data (line 128); book bid text is price×amount while asks are amount×price (lines 191/217). MarketDataSnapshot has no asset-key argument for prices/books, so all assets receive the same injected series. These are source findings, not live-market tests.

A suspected asset-sheet overflow at **320×800 standard text was not reproduced**: no Flutter layout exception occurred. The initial audit assertion expecting overflow was incorrect, then corrected and rerun. No overflow defect is claimed for that configuration.

## Service contracts: intended versus executable

The actual injectable market contract is [lib/demo/market_data.dart:5](/Users/windsor/GitHub/blocktransfer/investor-app/investor_mobile_app_ui/lib/demo/market_data.dart:5): synchronous prices(), holdings(), bids(), asks(), plus network/ledger/asOf/provenance metadata. DemoMarketData returns fixed synthetic values with offline-demo, null ledger and a fixed asOf; no transport or SDK calls. Metadata is not displayed by the reachable views. The other functional cross-widget contracts are VoidCallback/OpenDemo and a ValueChanged<String> draft callback. These are not backend APIs.

| Service | Requirement/evidence | Reachable implementation and production gap |
|---|---|---|
| Identity | Root README lines 9–23; Figma tax-ID/verification destinations | Fictional radio choices and unavailable handoffs. No Persona session creation, result processing, verified identity model, or error/retry/restart contract. |
| Existing-share intake | Root README lines 32–39 | No question, company selection, intake record, receipt, or manual-fulfillment status in reachable code. |
| Bank/funding | Root README lines 41–47; Quick Actions design | Profile says unavailable. No Plaid/Auth adapter, link state, deposit request/status or funding reconciliation. |
| Custody/recovery | Root README lines 25–30; Flutter README lines 19–43 | Existing-wallet import is explicitly blocked. Separate local seed primitives are documented and PR #6 is merged, but are not imported from main. No persistent custody/recovery workflow is established by this audit. No seed files/tests were read or run. |
| Trading/market | Root README lines 62–82; Trading/Buy/Submit frames | Synthetic snapshot and string drafts only; no asset/issuer-aware market fetch, structured order, signing, submission, execution/rejection status, idempotency, recurring investment, transfer or gift flow. Asset Trade sheet is a separate no-op. |
| Voting | Root README line 58; Vote Main frame | No meetings/propositions widget, voting model, entitlement check, cast/receipt adapter, or error state in reachable code. |
| Support | Root README lines 84–88; Notifications/Support frame | No Zendesk component or support action. Notifications are local draft strings. |
| Tax documents | Root README line 102; Settings and notification designs | Profile explicitly says unavailable. No document list/download, authorization, readiness, empty or error contract. |
| Settings | Root README lines 90–123 | No federation address assignment, contact editing, recurring preferences, dark-theme toggle, biometrics, PIN, beneficiary or feedback flow. |

The import closure's external imports are only Flutter material/cupertino and dart:math/dart:ui. No network, platform-channel, storage or service client was found in this reachable closure. The manifest's Stellar SDK dependency alone does not establish a runtime integration. This audit does not assess cryptographic strength, legal eligibility, or regulatory compliance.

## Verified Figma frame mapping

Figma MCP remains rate-limited; it was **not retried or upgraded** this turn. Native browser access worked. All entries below were individually selected, their exact node URL read, and a screenshot inspected. This is design evidence, not a rendered Flutter comparison or a complete prototype traversal. No frame was invented.

| Verified frame/node | Route/widget and reachable path | Observed design state; implementation gap |
|---|---|---|
| [Account Type 440:687](https://www.figma.com/design/nctdBygz0jAEyLrJrAl63L/Investor-App?node-id=440-687) | Welcome → _AccountType, [lib/views/onboarding/welcome.dart:57](/Users/windsor/GitHub/blocktransfer/investor-app/investor_mobile_app_ui/lib/views/onboarding/welcome.dart:57) | Six purple buttons ordered Individual, Joint, Minor, Trust, Company, Other; flags on Joint/Minor/Trust. Source implements that structure. Prototype onward routes differ from demo previews (table below). |
| [Intro-Portfolio View 388:1964](https://www.figma.com/design/nctdBygz0jAEyLrJrAl63L/Investor-App?node-id=388-1964) | Demo entry/tab 0 → PortfolioView, [lib/views/wallet/portfolio.dart:39](/Users/windsor/GitHub/blocktransfer/investor-app/investor_mobile_app_ui/lib/views/wallet/portfolio.dart:39) | Balance/chart/time ranges, meetings/vote, holdings/restricted shares, cash. Code has chart/holding scaffold, no time-range control, meeting/vote or cash/restricted breakdown. |
| [Discover View 388:2043](https://www.figma.com/design/nctdBygz0jAEyLrJrAl63L/Investor-App?node-id=388-2043) | Tab 1 → DiscoverView, [lib/views/wallet/discover.dart:13](/Users/windsor/GitHub/blocktransfer/investor-app/investor_mobile_app_ui/lib/views/wallet/discover.dart:13) | Public Stocks, Private Stocks and Bonds lists. Code only renders heading. |
| [Trading View 722:168](https://www.figma.com/design/nctdBygz0jAEyLrJrAl63L/Investor-App?node-id=722-168) | Portfolio holding → AssetView, [lib/views/wallet/assetview.dart:61](/Users/windsor/GitHub/blocktransfer/investor-app/investor_mobile_app_ui/lib/views/wallet/assetview.dart:61) | Price/chart/range controls, order book, statistics, share action, Trade and bottom tabs. Code lacks range/statistics/share controls and bottom tabs on the asset route. |
| [Buy Order 888:275](https://www.figma.com/design/nctdBygz0jAEyLrJrAl63L/Investor-App?node-id=888-275) | AssetView → slideTradeSheet, [lib/views/wallet/assetview.dart:265](/Users/windsor/GitHub/blocktransfer/investor-app/investor_mobile_app_ui/lib/views/wallet/assetview.dart:265) | Distinct price/notional, share quantity, Buy/Sell, Confirm, keypad. Actual sheet shares fields and has no functioning confirmation. |
| [Submit Order 888:320](https://www.figma.com/design/nctdBygz0jAEyLrJrAl63L/Investor-App?node-id=888-320) | No corresponding submit-order route | Design shows a detailed order summary, swipe-up sending and cancel. Trade tab only explicitly saves a synthetic draft. No order was submitted. |
| [Quick Actions 388:2095](https://www.figma.com/design/nctdBygz0jAEyLrJrAl63L/Investor-App?node-id=388-2095) | Closest shell position is tab 2 → TradeView, [lib/views/wallet/trade.dart:79](/Users/windsor/GitHub/blocktransfer/investor-app/investor_mobile_app_ui/lib/views/wallet/trade.dart:79) | Deposit/withdraw, transfer amount/asset/destination/confirm, receive and history. None exists in the current Trade tab. |
| [Notifications / Supprrt 388:2163](https://www.figma.com/design/nctdBygz0jAEyLrJrAl63L/Investor-App?node-id=388-2163) | Tab 3 → NotificationView, [lib/views/wallet/notification.dart:14](/Users/windsor/GitHub/blocktransfer/investor-app/investor_mobile_app_ui/lib/views/wallet/notification.dart:14) | Trades, dividends, vote receipts, tax docs, stock splits and Support button. Code contains only demo draft activity. |
| [Settings 388:2245](https://www.figma.com/design/nctdBygz0jAEyLrJrAl63L/Investor-App?node-id=388-2245) | Tab 4 → ProfileView and _DemoAccountDetails, [lib/views/wallet/profile.dart:14](/Users/windsor/GitHub/blocktransfer/investor-app/investor_mobile_app_ui/lib/views/wallet/profile.dart:14) | Account management, reinvestment and settings list. Code is a limited informational profile with two working tab shortcuts. |
| [Vote Main 1002:173](https://www.figma.com/design/nctdBygz0jAEyLrJrAl63L/Investor-App?node-id=1002-173) | No reachable widget/route | Annual meeting, reports/proxy, propositions, question and Vote. No implemented counterpart. |

The six actual prototype button interactions were read in the Prototype sidebar:

| Account | Exact button node | Figma destination label | Current code |
|---|---|---|---|
| Individual | [440:689](https://www.figma.com/design/nctdBygz0jAEyLrJrAl63L/Investor-App?node-id=440-689) | US Indv. Tax ID Number | Age → citizenship → preview |
| Joint | [445:390](https://www.figma.com/design/nctdBygz0jAEyLrJrAl63L/Investor-App?node-id=445-390) | Joint Account Info | Age → citizenship → preview |
| Minor | [445:392](https://www.figma.com/design/nctdBygz0jAEyLrJrAl63L/Investor-App?node-id=445-392) | Minor Verification | Preview only |
| Trust | [445:394](https://www.figma.com/design/nctdBygz0jAEyLrJrAl63L/Investor-App?node-id=445-394) | Trust Type | Age → citizenship → trust type → preview |
| Company | [445:396](https://www.figma.com/design/nctdBygz0jAEyLrJrAl63L/Investor-App?node-id=445-396) | Company Verification | Unavailable Company Verification |
| Other | [1605:318](https://www.figma.com/design/nctdBygz0jAEyLrJrAl63L/Investor-App?node-id=1605-318) | Company Verification | Unavailable Company Verification |

These are observed destination labels, not guessed target-node IDs. Onboarding destination frames, other pages, all prototype cancel/error interactions and full-entry flow were not comprehensively inspected. They are **unverified**, not claimed inaccessible. The original selected node 440:689 was restored; selection/zoom navigation did not edit design content.

## PR #10, checks and viewport evidence

PR #10 changes [lib/util/stockcard.dart:43](/Users/windsor/GitHub/blocktransfer/investor-app/investor_mobile_app_ui/lib/util/stockcard.dart:43) to Flexible text and a vertically growing balance pill (minHeight rather than fixed height, line 62). The existing [test/compact_portfolio_test.dart:18](/Users/windsor/GitHub/blocktransfer/investor-app/investor_mobile_app_ui/test/compact_portfolio_test.dart:18) covers:
- A long synthetic holding and exact balance at 320×800 with 1.75× text.
- App-entry Portfolio → asset navigation at 320/420×800 and 1.0/1.5× text.
- No reported layout exception and hit-testable holding.

All five cases passed. Additional captures at 320/420/1024×900 and 1.0/1.75× text also completed without layout exceptions. The compact name/balance wrap as intended. This is not proof for arbitrary text lengths, all locales, maximum OS accessibility sizes, keyboards or native devices.

Captures use the unchanged MyApp under a RepaintBoundary and the cached Roboto/MaterialIcons fonts. They are Flutter widget-test renders, not browser screenshots; test rendering can differ from production. They were generated as evidence, not compared to approved goldens.

| Width | Standard text | 1.75× text |
|---|---|---|
| 320 | [PNG](evidence/portfolio-320-1.0x.png) | [PNG](evidence/portfolio-320-1.75x.png) |
| 420 | [PNG](evidence/portfolio-420-1.0x.png) | [PNG](evidence/portfolio-420-1.75x.png) |
| 1024 | [PNG](evidence/portfolio-1024-1.0x.png) | [PNG](evidence/portfolio-1024-1.75x.png) |

| Check | Result |
|---|---|
| SDK | Existing sibling SDK, Flutter 3.50.3 / Dart 3.14.3, exact CI revision 493b58a7f990b9f69491a0116208c713946ece77 |
| Dependencies | Offline --enforce-lockfile passed using the SDK's existing pub-cache; no package/software installation |
| Format | Exit 1: 21 reachable-source/widget-test files checked; nine would change; --output=none wrote none |
| Existing tests | Exit 0: 19 passed across widget_test, demo_activity, demo_profile, compact_portfolio |
| Additional probes | Five behavioral/error probes and six captures passed; some probes intentionally assert the existing exceptions, so “passed” does not mean defect-free |
| Additional edge checks | Sell validation/outside dismissal passed; compact asset sheet at 320×800 had no exception, corrected audit expectation passed |
| Web | Exit 0: release JavaScript web build succeeded in 11.9 seconds; Wasm dry run also succeeded, not a Wasm runtime test |
| Preservation | HEAD/main/origin/main unchanged; 23 copied original Dart/manifest/lock files byte-identical to checkout. Initial/intermediate status: ?? .DS_Store. Final status: clean; .DS_Store absent, cause unverified and not an audit action. |

Formatting would change: lib/util/appcolors.dart, assetdata.dart, bidsandasks.dart, num_pad.dart, stockdata.dart; lib/views/wallet/block_transfer_parent_view.dart, discover.dart, notification.dart, trade.dart.

Dependency resolution initially failed with the default cache (flutter_lints absent, exit 69). Locating the existing sibling pub-cache resolved that without download/install. An initial format attempt before dependency resolution emitted include warnings and identified 12 files; the authoritative post-resolution check identified nine. Pub automatically edited analysis_options.yaml in the temporary copy; it was restored from the unchanged original before tests. The initial screenshot harness stalled on asynchronous font loading inside fake test time; it was stopped and corrected using runAsync. Captures were regenerated with the icon font. These are harness/setup issues, not claimed application regressions.

## Exact verification commands and artifacts

Working directory for Git checks: `/Users/windsor/GitHub/blocktransfer/investor-app`.
Working directory for Flutter/Dart checks: `/var/folders/n6/hvc9v1bj2sndhjm74r701c5w0000gn/T/investor-baseline-n0dc4xdl`.

```sh
git status --short --branch
git rev-parse HEAD main origin/main
git ls-remote https://github.com/blocktransfer/investor-app.git refs/heads/main
git merge-base --is-ancestor <each merge SHA listed above> HEAD
git show cd4becb --format=fuller -- investor_mobile_app_ui/lib/util/stockcard.dart investor_mobile_app_ui/test/compact_portfolio_test.dart
mdfind "kMDItemFSName == 'flutter' && kMDItemContentType == 'public.folder'"
git -C /Users/windsor/GitHub/blocktransfer/investor-activity-review/flutter-sdk-local rev-parse HEAD
/Users/windsor/GitHub/blocktransfer/investor-activity-review/flutter-sdk-local/bin/cache/dart-sdk/bin/dart --version
PUB_CACHE=/Users/windsor/GitHub/blocktransfer/investor-activity-review/flutter-sdk-local/pub-cache FLUTTER_SUPPRESS_ANALYTICS=true DART_SUPPRESS_ANALYTICS=true CI=true /Users/windsor/GitHub/blocktransfer/investor-activity-review/flutter-sdk-local/bin/flutter --no-version-check pub get --offline --enforce-lockfile
DART_SUPPRESS_ANALYTICS=true /Users/windsor/GitHub/blocktransfer/investor-activity-review/flutter-sdk-local/bin/cache/dart-sdk/bin/dart format --output=none --set-exit-if-changed lib test
PUB_CACHE=/Users/windsor/GitHub/blocktransfer/investor-activity-review/flutter-sdk-local/pub-cache FLUTTER_SUPPRESS_ANALYTICS=true DART_SUPPRESS_ANALYTICS=true CI=true /Users/windsor/GitHub/blocktransfer/investor-activity-review/flutter-sdk-local/bin/flutter --no-version-check test --no-pub test/widget_test.dart test/demo_activity_test.dart test/demo_profile_test.dart test/compact_portfolio_test.dart --reporter expanded
PUB_CACHE=/Users/windsor/GitHub/blocktransfer/investor-activity-review/flutter-sdk-local/pub-cache FLUTTER_SUPPRESS_ANALYTICS=true DART_SUPPRESS_ANALYTICS=true CI=true /Users/windsor/GitHub/blocktransfer/investor-activity-review/flutter-sdk-local/bin/flutter --no-version-check build web --no-pub --no-web-resources-cdn
PUB_CACHE=/Users/windsor/GitHub/blocktransfer/investor-activity-review/flutter-sdk-local/pub-cache FLUTTER_SUPPRESS_ANALYTICS=true DART_SUPPRESS_ANALYTICS=true CI=true /Users/windsor/GitHub/blocktransfer/investor-activity-review/flutter-sdk-local/bin/flutter --no-version-check test --no-pub test/baseline_audit_test.dart --update-goldens --reporter expanded
PUB_CACHE=/Users/windsor/GitHub/blocktransfer/investor-activity-review/flutter-sdk-local/pub-cache FLUTTER_SUPPRESS_ANALYTICS=true DART_SUPPRESS_ANALYTICS=true CI=true /Users/windsor/GitHub/blocktransfer/investor-activity-review/flutter-sdk-local/bin/flutter --no-version-check test --no-pub test/baseline_audit_test.dart --plain-name 'capture portfolio' --update-goldens --reporter expanded
PUB_CACHE=/Users/windsor/GitHub/blocktransfer/investor-activity-review/flutter-sdk-local/pub-cache FLUTTER_SUPPRESS_ANALYTICS=true DART_SUPPRESS_ANALYTICS=true CI=true /Users/windsor/GitHub/blocktransfer/investor-activity-review/flutter-sdk-local/bin/flutter --no-version-check test --no-pub test/baseline_edges_test.dart --reporter expanded
PUB_CACHE=/Users/windsor/GitHub/blocktransfer/investor-activity-review/flutter-sdk-local/pub-cache FLUTTER_SUPPRESS_ANALYTICS=true DART_SUPPRESS_ANALYTICS=true CI=true /Users/windsor/GitHub/blocktransfer/investor-activity-review/flutter-sdk-local/bin/flutter --no-version-check test --no-pub test/baseline_edges_test.dart --plain-name 'audit compact asset sheet layout' --reporter expanded
```

The format command preceded creation of the two audit-only test files: its 21-file result covers only copied repository files. Future reruns should exclude the audit files when comparing this baseline format result.

Artifacts:
- [Audit probes](test/baseline_audit_test.dart) and [probe output](audit-probes.log).
- [Edge probes](test/baseline_edges_test.dart), [initial edge output](audit-edges.log), and [corrected compact-sheet output](audit-compact-sheet.log). The initial log records the rejected overflow expectation; Sell passed in that run.
- [Capture output](audit-captures.log) and six PNGs above.
- [Built web index](build/web/index.html); build was not deployed or served.
- [GitHub metadata](github-baseline.json).
- Existing-test, dependency, format and build stdout are recorded in this conversation's tool results.

No remaining SDK/Figma access blocker prevents this baseline. Outstanding evidence gaps are full native/browser interaction coverage, approved visual comparison, uninspected prototype nodes/pages and the excluded seed/legacy code. Production implementation is blocked by the absent service workflows described above, not by this audit's tooling.

## Final workspace discrepancy

The penultimate preservation check showed `?? .DS_Store`; the final one showed only `## main...origin/main`. A filename existence check returned `DS_STORE_EXISTS False`, and `git check-ignore -v .DS_Store` returned exit 1 (not an ignore-rule explanation). No audit action removed it. This audit cannot certify its preservation or restore its unknown original bytes. Tracked repository files, the index and HEAD remained unchanged.
