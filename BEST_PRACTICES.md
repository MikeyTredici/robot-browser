# Guide Robot Framework - Bonnes Pratiques

Décisions d'architecture du framework.

## Table des Matières

- [Localisateurs Python](#localisateurs-python)
- [Cycle de Vie Navigateur](#cycle-de-vie-navigateur)
- [Configuration YAML](#configuration-yaml)
- [Assertions Séparées](#assertions-séparées)
- [Fichiers .resource](#fichiers-resource)
- [Nommage](#nommage)
- [Organisation](#organisation)
- [Structure Imports](#structure-imports)
- [Résumé](#résumé)

---

## Localisateurs Python

**Fichier: `resources/locators/login_locators.py`**
```python
class LoginPage:
    USERNAME_INPUT = "id=username"
    PASSWORD_INPUT = "id=password"
```

**Utilisation: `resources/pages/login_page.resource`**
```robot
*** Settings ***
Variables    ../locators/login_locators.py

*** Keywords ***
Input Username
    [Arguments]    ${username}
    Fill Text    ${LoginPage.USERNAME_INPUT}    ${username}
```

**Avantages:** Réutilisable (Robot/Python/API), autocomplétion IDE, source unique, namespacing, localisateurs dynamiques.

---

## Cycle de Vie Navigateur

**Décision: Browser par suite, Context par test**

```robot
*** Settings ***
Library    Browser    auto_closing_level=TEST
Suite Setup     Initialize Browser For Suite
Test Setup      Create Fresh Test Context
Suite Teardown  Close Browser    ALL
```

**Architecture:**
- **Browser** (~2s) - Processus coûteux, créé par suite
- **Context** (~50ms) - Cookies/storage isolés, créé par test
- **Page** (~10ms) - Onglet

**Performance:** 10 tests = 2s (suite) vs 20s (test). **Isolation:** Context frais = pas de fuite état. **`auto_closing_level=TEST`:** Cleanup auto.

---

## Configuration YAML

**Pattern ${ENVIRONMENT} avec interpolation de variables**

**Fichier: `resources/common/common_imports.resource`**
```robot
*** Settings ***
Variables         ../../config/environments/${ENVIRONMENT}.yaml

*** Variables ***
${ENVIRONMENT}    dev    # Défaut IDE
```

**Fonctionnement:**
1. `*** Variables ***` traité en premier → `${ENVIRONMENT}` = "dev"
2. `--variable ENVIRONMENT:staging` override
3. Import `Variables` charge le bon YAML

**Commandes:**
```bash
robot tests/                              # Défaut dev, aucun param
robot --variable ENVIRONMENT:staging tests/  # Override staging
```

**Pourquoi YAML vs TOML:**
- Compatible RF 5.x/6.x/7.x (TOML = 7.0+ seulement)
- Lisible pour 50+ variables
- Séparation secrets facile (dev.yaml + dev-secrets.yaml)
- Standard CI/CD (GitHub Actions, K8s, Docker)

**Ajouter environnement:**
```yaml
# config/environments/prod.yaml
BASE_URL: https://prod.example.com
BROWSER_TYPE: chromium
```
```bash
robot --variable ENVIRONMENT:prod tests/  # Aucun code à changer
```

---

## Assertions Séparées

**3 couches distinctes:**

**1. Pages** (`resources/pages/*.resource`) - Retourne données
```robot
Get Flash Message Text
    ${text}=    Get Text    ${LoginPage.FLASH_MESSAGE}
    RETURN    ${text}
```

**2. Assertions** (`resources/assertions/*.resource`) - Valide métier
```robot
Should Be Logged In Successfully
    ${message}=    Get Flash Message Text
    Should Contain    ${message}    You logged into a secure area
```

**3. Tests** (`tests/**/*.robot`) - Scénarios
```robot
User Can Login
    Navigate To Login Page
    Input Username    ${VALID_USERNAME}
    Should Be Logged In Successfully
```

**Raison:** Pages réutilisables (succès ET erreurs), responsabilité unique (UI ≠ règles métier), lisibilité.

---

## Fichiers .resource

**Décision:** `.resource` pour bibliothèques, `.robot` pour tests exécutables.

**Pourquoi:** Clarté sémantique, RF 6.0+ reconnaît, `robot resources/` skip auto, convention moderne.

---

## Nommage

### Classes Python pour Localisateurs

```python
class LoginPage:
    SUBMIT_BUTTON = "css=.submit"
class RegisterPage:
    SUBMIT_BUTTON = "css=.save"  # Pas conflit
```

**Avantages:** Namespacing (vs variables globales), docs, méthodes dynamiques, validation runtime.

### Pas de Base Page

**Pourquoi:** Browser Library a waits intégrés (`Click`, `Fill Text` attendent auto), YAGNI (créer "au cas où" = code inutilisé). **Ajouter si besoin:** Créer `resources/common/wait_utils.resource` quand vraie utilité.

### Pas Given/When/Then

```robot
User Can Login
    Navigate To Login Page      # Clair
    Input Username    ${USER}
    Should Be Logged In
```

**Raison:** RF ≠ Cucumber, pas de valeur ajoutée, indentation montre flow, maintenance (pas 4 aliases).

### Variables par Scope

**Officiel RF:**
- **Global/Suite/Test:** `${UPPER_CASE}`
- **Local/keyword:** `${lower_case}`

**Raison:** Clarté visuelle, évite shadowing, matche Python (UPPER_CASE = constantes).

---

## Organisation

### Par Fonctionnalité (pas type)

```
tests/
├── authentication/
│   ├── __init__.robot
│   ├── login_test.robot
│   └── logout_test.robot
└── checkout/
    └── checkout_flow_test.robot
```

**Raison:** Matche code dev, tags gèrent types (`[Tags] smoke authentication`), setup partagé (`__init__.robot`), maintenance (feature = un dossier).

**Exécution:**
```bash
robot --include smoke tests/
robot --include authentication AND regression tests/
```

---

## Structure Imports

**3 couches:**

```
resources/common/common_imports.resource (Global)
    ↓
tests/authentication/common.resource (Suite)
    ↓
tests/authentication/login_test.robot (Tests)
```

### Couche 1: Global

**`resources/common/common_imports.resource`**
```robot
*** Settings ***
Resource          ./browser_utils.resource
Resource          ../pages/login_page.resource
Resource          ../assertions/auth_assertions.resource
Variables         ../../config/environments/${ENVIRONMENT}.yaml

*** Variables ***
${ENVIRONMENT}    dev
```

### Couche 2: Suite

**`tests/authentication/common.resource`**
```robot
*** Settings ***
Resource          ../../resources/common/common_imports.resource
```

### Couche 3: Tests

**`tests/authentication/login_test.robot`**
```robot
*** Settings ***
Resource          ./common.resource

*** Test Cases ***
User Can Login
    Navigate To Login Page
    Input Username    ${VALID_USERNAME}
    Should Be Logged In Successfully
```

### Pourquoi 3 Couches?

**Pour 50+ tests:**
```
tests/
├── authentication/  (login, auth_assertions)
├── checkout/        (cart, checkout_assertions)
└── api/             (SANS browser!)
```

- `authentication/common.resource` = ressources auth
- `checkout/common.resource` = ressources checkout
- `api/common.resource` = API (pas browser)
- **Optimisé, modulaire**

**Sans couche suite:** Global = TOUT, API importe browser inutilement, 50+ imports.

### Nouvelle Suite

1. Créer `tests/new_suite/` + `tests/new_suite/common.resource`
2. Importer `Resource ../../resources/common/common_imports.resource`
3. Ajouter ressources spécifiques suite
4. Tests: `Resource ./common.resource`

**Quoi où:**
- **Global:** Browser utils, pages communes, YAML env
- **Suite:** Import global + spécifiques suite
- **Tests:** Import suite (une ligne)

### Dépannage

**"Variable '${VALID_USERNAME}' not found"** → Vérifier `${ENVIRONMENT}` défini, YAML existe, variable dans YAML.

**"Resource 'common_imports.resource' not exist"** → Chemin: `../../resources/common/common_imports.resource`.

**"Keyword 'Navigate To Login Page' not found"** → Vérifier chaîne imports: test → suite common → common_imports → login_page.

---

## Résumé

| Décision | Raison | Compromis |
|----------|--------|-----------|
| **Localisateurs Python** | Réutilisabilité, IDE, source unique, namespacing | Plus fichiers |
| **Browser/suite, context/test** | Performance (2s vs 20s), isolation | Comprendre Playwright |
| **YAML dynamique `${ENVIRONMENT}`** | Compatible tout RF, IDE-friendly, simple | Comprendre interpolation |
| **Assertions séparées** | Réutilisabilité, responsabilité unique | Couche extra |
| **Extension `.resource`** | Clarté, pas exécution accidentelle | Convention récente |
| **Classes Python localisateurs** | Namespacing, dynamique, docs | Python minimal |
| **Pas base page** | YAGNI, waits intégrés | Ajouter si besoin |
| **Pas Given/When/Then** | Pas de valeur, maintenance | Moins BDD |
| **Organisation par feature** | Matche dev, setup partagé | Tags pour types |
| **Variables par scope** | Clarté visuelle, pas shadowing | Retenir convention |
| **Imports 3 couches** | Scalabilité (50+), modularité | Layer extra |

**Dévier si:** Standards équipe différents, legacy, contraintes spécifiques, meilleure solution.

**But:** Tests maintenables/scalables, pas adhérence rigide.

---

**Mis à jour:** Janvier 2025 • **Version:** RF 7.4+, Browser 18.0+

**Références:** [RF Style Guide](https://docs.robotframework.org/docs/style_guide) • [How to Write Good Tests](https://github.com/robotframework/HowToWriteGoodTestCases) • [Browser Lib](https://marketsquare.github.io/robotframework-browser/) • [Playwright](https://playwright.dev/docs/best-practices) • [Page Object Pattern](https://martinfowler.com/bliki/PageObject.html)
