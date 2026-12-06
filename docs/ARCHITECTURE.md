# Digitravel — Modular Clean Architecture Blueprint

> **Purpose.** Context prompt (for humans and AI) for moving **Digitravel** (`digi_travel`,
> repo `client-mobile`) to the **Clean Architecture + modularization** approach taught in
> Dicoding's *Menjadi Flutter Developer Expert* course.
>
> The approach was learned and proven in **Cineblix** (`cineblix_flutter`), the course project.
> Cineblix is the reference for *how* (layers, packages, DI, tests). Digitravel's own features,
> stack and design system are the *what*.
>
> **Rules for whoever writes code:**
> - New or migrated code follows sections 4–7 exactly: module boundaries, layers, DI, navigation.
> - Keep Digitravel's existing tools (section 1.5). Do not swap them for Cineblix's.
> - The module grouping in section 3 is a **proposal**. Change it here first, then in code.
> - Migrate one module at a time. The app must build and pass tests after each step.

## 1. Course foundation

### 1.1 Clean Architecture: layers and the dependency rule

```
┌──────────────────────────── feature module ────────────────────────────┐
│  PRESENTATION            DOMAIN                       DATA              │
│  Page / Widget           Entity                       DTO (freezed)     │
│  Bloc ──────calls──────► UseCase ──uses──► Repository ◄──implements──   │
│  Event / State                             (abstract)   RepositoryImpl  │
│                                                          │              │
│                                                          ▼              │
│                                                  Remote: retrofit API   │
│                                                  Local: prefs / secure  │
└─────────────────────────────────────────────────────────────────────────┘
        Presentation ──► Domain ◄── Data          (arrows = "depends on")
```

- **Domain is the center.** It depends on nothing but `core` (no Flutter widgets, no Dio,
  no retrofit, no JSON). It holds entities, abstract repositories and use cases.
- **Data depends on Domain.** It implements the abstract repository (dependency inversion)
  and maps DTOs to entities.
- **Presentation depends on Domain only.** A Bloc calls use cases and never sees DTOs,
  `ApiService`, Dio or storage.
- **Errors cross layers as values.** The API throws. The repository turns that into
  `Either<Failure, T>` through `guardData` / `guardResponse`. The Bloc turns `Left` into
  an error state.

Request flow:

```
UI event ─► Bloc ─► UseCase.call(params) ─► Repository (abstract)
        ─► RepositoryImpl ─► retrofit API ─► Dio (interceptors) ─► backend
TResponse<DTO> ─► guardData ─► toEntity() ─► Either<Failure, Entity> ─► State ─► UI
```

### 1.2 Modularization: splitting the app into packages

| Kind | Contains | Depends on |
|---|---|---|
| **App shell** (`lib/`) | `main.dart`, `injection.dart` (composition root), go_router config, tab shell, splash, app-level blocs provider | every module |
| **`core`** | network, error, use case base, currency, l10n, design system, shared widgets, generic helpers, route paths | third-party packages only |
| **Feature module** (`modules/<name>`) | one business area, with its own data / domain / presentation | `core` + other modules' **public domain** (section 4) |
| **`test_support`** | shared test fakes | dev dependency only |

Why split:
- A change inside one module cannot break another module's code.
- Each module is analyzed and tested on its own.
- `core` is written once and reused.
- Only the app shell knows every feature.

### 1.3 Dependency injection: the glue

Each module describes its own object graph in `registerXxxModule(GetIt)`. The app shell
calls them all in `initDependencies()`. Classes get dependencies **only through their
constructors**, so tests pass fakes straight in.

### 1.4 Course topics in Digitravel

| Course topic | Digitravel today | Target |
|---|---|---|
| Clean Architecture | data / domain / presentation folders in most features. DTOs are used as domain types | entity in domain, DTO + `toEntity()` in data |
| Dependency injection (`get_it`) | `lib/injection.dart` + `<feature>_injection.dart` | same, one per module |
| Reactive state (BLoC) | 31 Blocs + 6 Cubits, freezed states | same |
| Modularization | single package, features in `lib/src/features/` | packages in `modules/` (section 3) |
| Error handling (`Either`) | `dartz` + `guardData` / `guardResponse` | same, in `core` |
| TDD / testing | about 80 tests in a flat `test/` | tests inside each module (section 9) |
| Security | Firebase App Check, secure storage, `AuthInterceptor` | same. SSL pinning **TODO (decide)** |
| Firebase Analytics / Crashlytics | Analytics via `AnalyticsHelper` | same. Crashlytics **TODO (decide)** |
| CI | **TODO (check)** | analyze + test every module + build (section 9) |

### 1.5 Tools: course default vs Digitravel (keep Digitravel's)

| Concept | Course / Cineblix | Digitravel (keep) |
|---|---|---|
| `Either` result | `dartz` (course) / `fpdart` (Cineblix) | `dartz` |
| HTTP client | `http` / `dio` | `dio` + `retrofit` |
| JSON / models | hand-written `fromJson` | `freezed` + `json_serializable` |
| State | `provider` → `flutter_bloc` | `flutter_bloc` + `hydrated_bloc`, freezed events/states |
| Navigation | named routes / callbacks | `go_router` |
| UI kit | Material | Cupertino |
| Use case | plain class with `call()` | `UseCase<T, Params>` + `NoParams` |
| Exception → `Failure` | try/catch / `guard()` | `guardData` / `guardResponse` |
| Test doubles | `mockito` / fakes | fakes (e.g. `checkout_revamp_fakes.dart`) |

## 2. Digitravel today (starting point)

- One package `digi_travel`: `lib/src/{config, core, common, features, router}`.
- 34 folders under `lib/src/features/`, each with an optional `<feature>_injection.dart`:
  - **Full layers:** auth, esim, affiliate_program, cart, address, home_revamp, topup_sim,
    wishlist, profile, checkout_revamp, transaction_list, destination_revamp, notification, free_esim.
  - **No domain layer:** account_info, cart_revamp, detail_product, detail_transaction,
    detail_variant, faq, help, multi_country, my_plans, privacy_policy, terms.
  - **Presentation only:** payment, search, region, promo, country, connectivity.
  - **App shell:** app (tabs, splash, theme/locale cubit), device (registration service).
- One `ApiService` (retrofit) in `core/network`, built from per-domain mixins (`$Wishlist`,
  `$Cart`, …). All DTOs live in `core/network/responses/<domain>/`.
- Repositories return DTOs (for example `WishlistItem`). There is no separate entity layer.
- Features import each other freely, so packages cannot be split as-is. Most-imported
  layers: `esim/domain` (17 imports from other features), `home_revamp/data` (14),
  `checkout_revamp/presentation` (11), `auth/presentation` (11), `profile/domain` (8),
  `detail_product/presentation` (7). There are cycles too (auth ↔ profile, esim ↔ home_revamp).

## 3. Target module map (proposal)

Group features by business area so there are about 14 packages, not 34.

| Module (`modules/`) | Current folders it absorbs | Responsibility |
|---|---|---|
| `core` | `core/*`, `common/*`, `l10n/`, `connectivity` | network, error, use case base, currency, design system, shared widgets, helpers, route paths, app-wide connectivity & currency blocs |
| `auth` | `auth`, `device` | sign-in (email / Google / Apple), session, token refresh, device registration. Exposes `AuthBloc` |
| `profile` | `profile`, `account_info`, `affiliate_program` | profile, account info, affiliate / referral program |
| `esim` | `esim`, `my_plans`, `free_esim` | eSIM products and plans, activation, install, active eSIMs, free eSIM. Owns the shared product / plan domain |
| `destination` | `destination_revamp`, `country`, `region`, `multi_country`, `search` | browsing destinations / countries / regions, search |
| `product` | `detail_product`, `detail_variant` | product and variant detail |
| `wishlist` | `wishlist` | favorites. Exposes `WishlistBloc` (app-wide) |
| `cart` | `cart`, `cart_revamp` | cart. Exposes `CartBloc` (app-wide) |
| `checkout` | `checkout_revamp`, `payment`, `address` | checkout, shipping address, payment (Airwallex / webview) |
| `topup` | `topup_sim` | top-up of physical SIM cards |
| `transaction` | `transaction_list`, `detail_transaction` | order history and detail |
| `home` | `home_revamp`, `promo` | home tab: banners, vouchers, referral summary, quantity discount, promos |
| `notification` | `notification` | inbox and push. Exposes `NotificationUnreadBloc` |
| `support` | `help`, `faq`, `terms`, `privacy_policy` | static or content pages, live chat |
| App shell `lib/` | `app`, `config`, `router` | `main.dart`, `injection.dart`, `CupertinoApp.router`, tab shell, splash, app cubit (theme / locale) |

## 4. Dependency rules

Target graph (arrows = "may depend on"; every module also depends on `core`):

```
                 ┌──────────────────── app shell (lib/) ────────────────────┐
                 │ depends on every module, owns router + injection root    │
                 └──────────────────────────────────────────────────────────┘
 home ─────► esim · destination · profile · auth        (domain / app-wide bloc only)
 product ──► esim · wishlist · cart · auth
 checkout ─► cart · esim
 topup ────► esim · checkout
 transaction ► esim
 destination ► esim
 profile ──► auth
 auth, esim, wishlist, cart, notification, support ──► core only
```

Rules:
1. **No cycles.** If two modules need each other, move the shared part down into the lower
   module's domain or into `core`.
2. **Only through the public barrel.** A module imports another only via
   `package:<module>/<module>.dart`. That barrel exports:
   - its `registerXxxModule`,
   - its **domain** (entities, abstract repositories, use cases),
   - its **app-wide bloc**, if it has one (Auth, Profile, Wishlist, Cart, NotificationUnread).
3. **Never import another module's `data/` or pages / widgets.** Today's imports of
   `checkout_revamp/presentation`, `detail_product/presentation` and `home_revamp/data`
   must become navigation (section 6), shared widgets in `core`, or domain use cases.
4. **Shared DTOs** (`TResponse`, `Pagination`, `wire_values`, `esim_status`, …) live in
   `core`. Feature DTOs live in the module's `data/`.
5. `core` never imports a module.

## 5. Clean Architecture inside a module

Example: `wishlist`, a real Digitravel feature, shown in its target shape.

```
modules/wishlist/
├── pubspec.yaml
├── lib/
│   ├── wishlist.dart                 public barrel
│   ├── wishlist_injection.dart       registerWishlistModule(GetIt)
│   └── src/
│       ├── data/
│       │   ├── datasources/wishlist_api.dart        retrofit @RestApi for /wishlist
│       │   ├── models/wishlist_item_dto.dart        freezed + json
│       │   └── repositories/wishlist_repository_impl.dart
│       ├── domain/
│       │   ├── entities/wishlist_item.dart
│       │   ├── repositories/wishlist_repository.dart
│       │   └── usecases/get_wishlist.dart, add_to_wishlist.dart, remove_from_wishlist.dart
│       └── presentation/
│           ├── bloc/wishlist_bloc.dart, wishlist_event.dart, wishlist_state.dart
│           ├── pages/wishlist_page.dart
│           └── widgets/wishlist_card_widget.dart, wishlist_shimmer_card_widget.dart
└── test/
```

Module `pubspec.yaml`: `flutter`, `core` (path), `dartz`, `dio`, `retrofit`,
`freezed_annotation`, `json_annotation`, `flutter_bloc`, `equatable`, `get_it`. Dev:
`flutter_test`, `build_runner`, `freezed`, `json_serializable`, `retrofit_generator`,
`test_support` (path). Run codegen per module (`dart run build_runner build` inside it).

Inside a module, imports are relative (`../domain/...`). Across modules, use only the barrel.

### 5.1 Domain

```dart
class WishlistItem extends Equatable {
  const WishlistItem({required this.id, required this.productId, required this.name});
  final String id;
  final String productId;
  final String name;
  @override
  List<Object?> get props => [id, productId, name];
}

abstract class WishlistRepository {
  Future<Either<Failure, List<WishlistItem>>> getWishlist();
  Future<Either<Failure, List<WishlistItem>>> addItem(AddWishlistItem item);
  Future<Either<Failure, List<WishlistItem>?>> removeItem(String wishlistItemId);
}

class GetWishlist implements UseCase<List<WishlistItem>, NoParams> {
  const GetWishlist(this._repository);
  final WishlistRepository _repository;

  @override
  Future<Either<Failure, List<WishlistItem>>> call(NoParams params) =>
      _repository.getWishlist();
}
```

- Entities are plain `Equatable` classes. Use `freezed` only if `copyWith` is really needed.
  No JSON annotations.
- One use case per action, implementing `UseCase<T, Params>`.

### 5.2 Data

```dart
@RestApi()
abstract class WishlistApi {
  factory WishlistApi(Dio dio) = _WishlistApi;

  @GET('/wishlist')
  Future<TResponse<List<WishlistItemDto>>> getWishlist();
  // POST /wishlist, DELETE /wishlist/{wishlistItemId}
}

class WishlistRepositoryImpl implements WishlistRepository {
  const WishlistRepositoryImpl(this._api);
  final WishlistApi _api;

  @override
  Future<Either<Failure, List<WishlistItem>>> getWishlist() async =>
      (await guardData(_api.getWishlist, fallbackMessage: 'Gagal memuat daftar favorit'))
          .map((items) => items.map((e) => e.toEntity()).toList());
}
```

- Each module owns its retrofit client, built from the shared `Dio` in `core`. This replaces
  the module's mixin in the global `ApiService`. During migration, a module may still use
  `ApiService` until its client is moved.
- DTOs (`freezed` + `json_serializable`) stay in `data/` and convert with `toEntity()`.
- Every API call goes through `guardData` / `guardResponse`. No try/catch in repositories.
- Compare backend strings through `wire_values` enums (`.matches(raw)`), never with literals.
- Local storage (shared prefs, secure storage, hydrated cache) is a local data source
  behind the same repository.

### 5.3 Presentation

- A Bloc depends **only on use cases**. They are injected by named constructor parameters
  and stored as private finals (the current `WishlistBloc` style).
- Events and states use `freezed` (existing Blocs) or `Equatable` (newer Blocs). Pick one
  per module and stay with it.
- Page-level Blocs are created where the page is built:
  `BlocProvider(create: (_) => GetIt.I<XxxBloc>()..add(const XxxEvent.started()))`.
- App-wide Blocs are created once in the app shell's `MultiBlocProvider`. Their module
  exports them so other modules can `context.read<AuthBloc>()`.
- Loading = the feature's own shimmer. Empty / error = `SharedEmptyStateWidget`.
  Failure text = `failure.displayMessage`.

### 5.4 Public barrel

```dart
library;

export 'src/domain/entities/wishlist_item.dart';
export 'src/domain/repositories/wishlist_repository.dart';
export 'src/domain/usecases/add_to_wishlist.dart';
export 'src/domain/usecases/get_wishlist.dart';
export 'src/domain/usecases/remove_from_wishlist.dart';
export 'src/presentation/bloc/wishlist_bloc.dart';   // app-wide bloc
export 'src/presentation/pages/wishlist_page.dart';  // used only by the app shell router
export 'wishlist_injection.dart';
```

## 6. Navigation (go_router across modules)

- The router (`@TypedGoRoute` + `router.g.dart`, `AppTabPage`, redirects, deep links)
  stays in the **app shell**. It is the only code that imports every module's pages.
- Route **paths** are plain constants in `core` (for example `AppRoutes.wishlist`,
  `AppRoutes.productDetail(id)`). A module navigates with
  `context.push(AppRoutes.productDetail(id))` and never imports another module's page.
- Typed route classes are used only inside the app shell.
- Passing a complex object between modules: send an id, and the target module loads it.
  `extra:` is only for objects whose type lives in `core` or in the target module's domain.

## 7. Dependency injection (`get_it`)

### 7.1 Composition root

`lib/injection.dart` keeps the current shape:

```dart
final getIt = GetIt.instance;

void initDependencies(AppDependencies dependencies) {
  registerCoreModule(getIt, dependencies); // Dio, ApiService (transitional), helpers
  registerAuthModule(getIt);
  registerProfileModule(getIt);
  registerEsimModule(getIt);
  registerDestinationModule(getIt);
  // ... every module, lower modules first
}
```

`AppDependencies.initialize()` (`.env`, Dio, HydratedBloc storage, Remote Config) runs in
`main.dart` before `initDependencies`, as it does now.

### 7.2 Per-module registration

```dart
void registerWishlistModule(GetIt getIt) {
  getIt
    ..registerLazySingleton(() => WishlistApi(getIt<Dio>()))
    ..registerLazySingleton<WishlistRepository>(
      () => WishlistRepositoryImpl(getIt<WishlistApi>()),
    )
    ..registerLazySingleton(() => GetWishlist(getIt<WishlistRepository>()))
    ..registerLazySingleton(() => AddToWishlist(getIt<WishlistRepository>()))
    ..registerLazySingleton(() => RemoveFromWishlist(getIt<WishlistRepository>()))
    ..registerFactory(
      () => WishlistBloc(
        getWishlist: getIt<GetWishlist>(),
        addToWishlist: getIt<AddToWishlist>(),
        removeFromWishlist: getIt<RemoveFromWishlist>(),
      ),
    );
}
```

| Kind | Registration |
|---|---|
| retrofit client / local data source | `registerLazySingleton` |
| Repository | `registerLazySingleton<AbstractRepo>(() => Impl(...))`, always under the abstract type |
| Use case | `registerLazySingleton` |
| Bloc / Cubit | `registerFactory` |
| Bloc with a runtime argument | `registerFactoryParam<Bloc, P, void>` (like `HomeRevampBloc` with `isAuthenticated`) |

Rules:
- Register bottom-up: data source → repository → use cases → Bloc.
- A module registers only its own classes. It may **resolve** another module's use cases
  (for example `home` resolving `GetAllActiveEsims` from `esim`), because that module's
  register function runs earlier in `initDependencies`.
- `getIt<T>()` is called only inside registration functions and `BlocProvider.create`.

## 8. `core` and design system

### 8.1 `core` contents

| Area | From today's code |
|---|---|
| Network | `core/network`: Dio setup, interceptors (`AuthInterceptor`, `HttpStatusInterceptor`, `CurrencyInterceptor`, logger / Alice), `remote_request.dart` (`guardData`, `guardResponse`), shared DTOs (`responses/api`, `responses/shared`), converters |
| Error | `core/error`: `Failure` (`code`, `errors`, `fromBackend`, `displayMessage`, `has(ApiErrorCode.x)`), exceptions |
| Use case base | `core/usecase/usecase.dart` |
| Currency | `core/currency` (app-wide currency bloc, `supportsPhysical` gating) |
| Middleware / extension | `core/middleware`, `core/extension` |
| Helpers | generic `common/helper` files (formatter, platform, permission, shared prefs, session storage, analytics, remote config, error / status localizers). Feature-specific helpers (e.g. `esim_helper`, `airwallex_helper`) move into their module |
| Constants / route paths | `common/constants` + new `AppRoutes` |
| l10n | `lib/l10n` (`app_id.arb` is the template, `app_en.arb`). Indonesian is the default locale |
| Design system | `common/theme` + `core/widgets` (section 8.2) |
| Connectivity | `features/connectivity` (app-wide bloc) |

### 8.2 Design system (Digitravel's own)

The source of truth is `.claude/design-system/skills.md` in `client-mobile`. Summary:

- **Base:** `CupertinoApp` and Cupertino widgets, not Material. `AppTheme.lightTheme` and
  `AppTheme.darkTheme` return `CupertinoThemeData`. `AppCubit` overrides theme and locale.
- **Font:** Futura, bundled. w400 maps to Futura Medium and w600 to Futura Demi.
- **Type scale:** `AppTextStyles.normal` / `AppTextStyles.emphasized`, following the iOS ramp:
  `largeTitle` 34, `title1`–`title3`, `headline` / `body` 17, `callout` 16,
  `subheadline` 15, `footnote` 13, `caption1` / `caption2`.
- **Brand colors:** `assets/colors/colors.xml` → `ColorName` (`colors.gen.dart`, flutter_gen):
  `primary` `#FF00CC`, `secondary` `#00616E`, `success` `#6CFF1D`, plus tab bar and status colors.
- **Semantic colors:** `ColoringHelper`, light / dark aware: `pageSurface`, `cardSurface`,
  `cardBorder`, `insetTileSurface`, `successLabel`, `labelColor`, shimmer colors.
- **Color rules:** brand green is for fills only; green text or icons use `successLabel`.
  Destructive actions use `systemRed`.
- **Cards:** `cardSurface` background, 1px `cardBorder`, radius 18. Spacing: 16 between
  sections, 12 inside a section, 2 between a label and its value.
- **Buttons:** `CustomButtonFilled` with variants `filled`, `bordered`, `dottedBordered`.
  - Full-width CTA: height 52, radius 26.
  - Inline card action: `width: null`, height 36, radius 10, font 13.
  - Set the color only with `color:`.
- **Bottom bars:** pinned actions use `SharedActionBottomBarWidget` +
  `SharedBottomBarContainerWidget`. Price + CTA bars use `SharedCustomV2ActionBarWidget`.
  The floating capsule `action:` is deprecated.
- **States:** empty / error use `SharedEmptyStateWidget`. Loading uses the feature's own
  shimmer (`SharedShimmerBlock`), not a spinner.
- **Currency gating:** physical products are hidden, not locked, when
  `!currency.supportsPhysical`.
- **Widget placement:** used by 2 or more modules → `core/widgets` with the `shared_*` /
  `custom_*` prefix. Used by one module → that module's `presentation/widgets/`.
  Today's `core/widgets/esim` and `core/widgets/destination` move into `esim` / `destination`
  unless other modules use them.

## 9. Testing & quality

Tests move from the flat `test/` folder into each module's `test/`. Test per layer (TDD):

| Layer | What to test | How |
|---|---|---|
| DTO | `fromJson` → `toEntity()` | unit test with a JSON fixture |
| Repository impl | success → `Right(entities)`, envelope `success:false` → `ServerFailure` with code, Dio error → `Failure` | fake retrofit client or fake Dio adapter (`test_support`) |
| Use case | forwards to repository | fake repository |
| Bloc / Cubit | state sequence for success / failure / empty | real use cases over a fake repository (like `checkout_revamp_fakes.dart`) |
| Page / widget | shimmer, empty / error, data, actions | widget test with GetIt registrations, `tearDown(GetIt.I.reset)` |
| App shell | routing, auth redirect, tab shell | `test/` in the app root |

- `test_support` holds shared fakes (fake Dio adapter, `TResponse` builders).
- Lints come from `analysis_options.yaml`, shared by every module.
- CI: `flutter pub get` in the app and every module → `build_runner` per module →
  `flutter analyze` → `flutter test` in the app and every module → build.

## 10. Migration plan (one module per step)

Work from the bottom of the dependency graph up, so each step's dependencies already exist.

1. **Prepare the shell:** add a `modules/` folder and `AppRoutes` path constants. Switch
   cross-feature `context.push(...)` / typed-route calls to the path constants.
2. **`core` package:** move `core/*`, `common/*`, `l10n`, `connectivity`. The app depends on
   it through `path:`. Fix imports.
3. **Leaf modules** (core only): `support`, `notification`, `wishlist`, `cart`, `auth`, `esim`.
   For each one:
   - move the folders,
   - add the barrel and `registerXxxModule`,
   - split out its own retrofit client,
   - add entities + `toEntity()`,
   - move its tests.
4. **Break the cycles** before moving the next layer. `auth` must not import `profile` or
   `esim`, and `esim` must not import `home_revamp` / `checkout_revamp` / `detail_product`
   pages. Replace those imports with route paths or domain use cases.
5. **Middle modules:** `profile`, `destination`, `product`, `checkout`.
6. **Top modules:** `topup`, `transaction`, `home`.
7. The app shell keeps only `main.dart`, `injection.dart`, router, tab shell and splash.
8. After every step: codegen, `flutter analyze`, all tests, and a manual smoke test of the
   moved flow.

### Checklist: a new feature module

1. `modules/<name>/` package. Add the path dependency in the app (and in any module that
   is allowed to use it).
2. `domain/`: entities, abstract repository, use cases (`UseCase<T, Params>`).
3. `data/`: retrofit client on the shared `Dio`, freezed DTOs with `toEntity()`, repository
   impl through `guardData` / `guardResponse`.
4. `presentation/`: Bloc using use cases only, page, widgets built from `core` design
   system components.
5. `<name>_injection.dart`: `registerXxxModule(GetIt)` registering bottom-up.
6. Barrel: domain + app-wide bloc (if any) + page + register function.
7. App shell: call `registerXxxModule` in `initDependencies`, add the route, add `AppRoutes` paths.
8. Tests for every layer in `modules/<name>/test`.

## 11. Open decisions

| Decision | Notes |
|---|---|
| Final module grouping | section 3 is a proposal |
| Freezed vs Equatable for new Bloc states | the codebase has both |
| Keep one global `ApiService` or a retrofit client per module | target is per module. Keeping it global blocks moving DTOs out of `core` |
| SSL pinning | course topic. Not in Digitravel today |
| Crashlytics | course topic. Only Analytics is set up today |
| CI provider | not checked yet |
| Update `CODE_AGREEMENT.md` | its folder names (`module/`, `shared/`, `model/`, `core/route/`) are already out of date |
