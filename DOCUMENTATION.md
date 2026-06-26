# Skor HVC - Inventory Pick

Version application : `1.0.0.3`

Politique source : telechargement du code source autorise via `resourceExposurePolicy.allowDownloadingSource = true`.

Projet AL : `C:\Users\guillaume\Documents\SKOR CONSEIL\HVC\Inventory Pick`

Layout RDLC de travail : `C:\Users\guillaume\Downloads\test.rdlc`

Derniere mise a jour : 2026-06-26

## Plage d'objets

Plage declaree dans `app.json` : `50100..50110`

| ID | Type | Nom objet | Fichier | Role |
| --- | --- | --- | --- | --- |
| 50100 | reportextension | `InventoryPickReportExt` | `InventoryPickReportExt.al` | Etend le report standard `Picking List` pour exposer les donnees utiles au RDLC. |
| 50101 | reportextension | `PhysInvOrderExt` | `PhysInvOrderExt.al` | Ajoute le GTIN au report `Phys. Invt. Recording`. |
| 50103 | pageextension | `InventoryPickLinesExt` | `InventoryPickLinesExt.al` | Ajoute les colonnes de controle quantite sur les lignes d'Inventory Pick. |
| 50104 | tableextension | `Whse. Activity Line Ext` | `WarehouseActivityLineExt.al` | Ajoute le FlowField `SO Qty. Ordered` sur `Warehouse Activity Line`. |
| 50105 | pageextension | `Sales Order List Ext` | `SalesOrderListExt.al` | Ajoute une action de suppression multiple dans la liste des commandes de vente. |
| 50106 | codeunit | `Delete Multiple Sales Orders` | `DeleteMultipleSalesOrders.al` | Gere la suppression multiple des commandes de vente selectionnees. |
| 50106 | tableextension | `Warehouse Activity Header Ext` | `WarehouseActivityHeaderExt.al` | Ajoute le FlowField `SO Customer Name` sur `Warehouse Activity Header`. |
| 50107 | permissionset | `SKOR DELETE MULTI SO` | `DeleteMultipleSalesOrdersPermSet.al` | Donne acces au codeunit de suppression multiple. |
| 50107 | pageextension | `Inventory Picks List Ext` | `InventoryPicksListExt.al` | Ajoute le nom du client SO dans la liste des Inventory Picks. |

## Plage de champs

| Table etendue | Champ | ID | Type | Source / calcul | Role |
| --- | --- | --- | --- | --- | --- |
| `Warehouse Activity Line` | `SO Qty. Ordered` | 50100 | Decimal FlowField | `Sales Line`.Quantity, filtre sur commande de vente et ligne source | Quantite commandee sur la ligne de commande de vente liee. |
| `Warehouse Activity Header` | `SO Customer Name` | 50101 | Text[100] FlowField | `Sales Header`.`Sell-to Customer Name`, filtre sur `Source No.` | Nom client de la commande de vente liee a l'Inventory Pick. |

## Inventory Picks - Menu

Objet : `pageextension 50107 "Inventory Picks List Ext" extends "Inventory Picks"`

Ajout fonctionnel :

- Ajoute la colonne `SO Customer Name` apres `Source No.`.
- La colonne affiche le nom du client depuis la commande de vente liee.
- Le champ est calcule via le FlowField `Warehouse Activity Header`.`SO Customer Name`.

But metier : permettre d'identifier rapidement le client dans la liste des `INVTPI`, sans ouvrir chaque document.

## INVTPI - Document Business Central

Objet : `pageextension 50103 "InventoryPickLinesExt" extends "Invt. Pick Subform"`

Colonnes ajoutees sur les lignes :

- `SO Qty. Ordered` : quantite commandee sur la ligne de Sales Order.
- `SO Qty. Diff.` : ecart calcule entre la quantite commandee et la quantite de l'Inventory Pick.

Calcul de l'ecart :

```al
SOQtyDiff := Rec."SO Qty. Ordered" - Rec.Quantity;
```

Exemple : si `SO Qty. Ordered = 30` et `Quantity = 1`, alors `SO Qty. Diff. = 29`.

Mise en evidence :

- Si `SO Qty. Ordered` est different de 0 et que l'ecart est different de 0, le style est `Unfavorable`.
- Sinon, le style est `None`.

But metier : faire apparaitre les lignes pour lesquelles la quantite de l'Inventory Pick ne couvre pas la quantite commandee.

## Picking List - Document imprime

Objets :

- `reportextension 50100 InventoryPickReportExt extends "Picking List"`
- Layout RDLC : `C:\Users\guillaume\Downloads\test.rdlc`

Donnees exposees au dataset RDLC :

- `SourceDocumentTxt`
- `SourceNoTxt`
- `CustomerNameTxt`
- `CustomerNoTxt`
- `SalesOrderNoTxt`
- `CustomerAddressTxt`
- `CustomerAddress2Txt`
- `CustomerPostCodeTxt`
- `CustomerCityTxt`
- `CustomerCountryCodeTxt`
- `GTINTxt`

En-tete imprime :

- Titre `Picking List` et societe.
- Code magasin.
- Numero `INVTPI`.
- Numero de Sales Order.
- Nom client avec code client entre parentheses, par exemple `PICK & BUY LTD CASCAVELLE (28)`.
- Adresse de livraison client.
- Date, heure et utilisateur alignes a droite.
- Numero de page en bas a droite.

Tableau imprime :

- `Item No.`
- `GTIN`
- `Description`, agrandie avec retour a la ligne pour lire l'article complet.
- `Qty. (Base)`
- `Unit of Measure Code`
- `Shipment date`
- `QTY`
- `Qty. Handled`, avec espace de saisie au stylo.

Informations retirees ou masquees du layout imprime :

- `Source No.` / numero SO en colonne de ligne.
- `Variant Code`.
- `Shelf No.`.
- Blocs techniques inutiles du report standard.

Mise en page :

- Alternance legerement grisee une ligne sur deux pour faciliter la lecture.
- Colonne `QTY` mise en avant et lisible.
- Zone `Qty. Handled` prevue pour remplissage manuel.
- Marges reduites et body ajuste pour eviter les pages blanches supplementaires.

## Sales Order List

Objet : `pageextension 50105 "Sales Order List Ext" extends "Sales Order List"`

Ajout fonctionnel :

- Action `Delete Selected Orders` dans le groupe `processing`.
- Permet de supprimer plusieurs commandes de vente selectionnees apres confirmation.
- Utilise le codeunit `Delete Multiple Sales Orders`.

Protection :

- L'action est protegee par `AccessByPermission = codeunit "Delete Multiple Sales Orders" = X`.
- Le permissionset `SKOR DELETE MULTI SO` donne l'acces au codeunit.

## Delete Multiple Sales Orders

Objet : `codeunit 50106 "Delete Multiple Sales Orders"`

Comportement :

- Recupere les commandes selectionnees dans la liste.
- Demande confirmation avant suppression.
- Collecte les numeros de commandes avant suppression pour eviter les conflits de curseur.
- Supprime chaque commande via `Delete(true)`.
- Utilise une `TryFunction` pour continuer si une commande ne peut pas etre supprimee.
- Retourne un message recapitulatif avec le nombre de commandes supprimees et les erreurs eventuelles.

## Phys. Invt. Recording

Objet : `reportextension 50101 "PhysInvOrderExt" extends "Phys. Invt. Recording"`

Ajout fonctionnel :

- Ajoute la colonne dataset `GTIN` sur `Phys. Invt. Record Line`.
- La valeur vient de `Item.GTIN`.

## Notes techniques

- Le GTIN du Picking List cherche d'abord dans `Item Reference`, puis retombe sur `Item.GTIN`.
- Le GTIN est expose sur le dataitem `WhseActLine`, car c'est ce dataitem qui alimente les lignes visibles du RDLC.
- Les champs client et adresse du Picking List viennent du `Sales Header` lie au `Source No.` lorsque la source est une commande de vente.
- Le layout RDLC est sensible aux dimensions du body, du header et du footer. Une hauteur trop grande peut generer une page blanche.

## Fichiers principaux

| Fichier | Description |
| --- | --- |
| `app.json` | Manifest de l'extension, version et plage d'IDs. |
| `InventoryPickReportExt.al` | Dataset du Picking List imprime. |
| `InventoryPickLinesExt.al` | Colonnes de controle quantite sur les lignes INVTPI. |
| `InventoryPicksListExt.al` | Nom client dans la liste des Inventory Picks. |
| `WarehouseActivityLineExt.al` | FlowField quantite commandee SO. |
| `WarehouseActivityHeaderExt.al` | FlowField nom client SO. |
| `SalesOrderListExt.al` | Action de suppression multiple sur Sales Order List. |
| `DeleteMultipleSalesOrders.al` | Logique de suppression multiple. |
| `DeleteMultipleSalesOrdersPermSet.al` | Permissions pour la suppression multiple. |
| `PhysInvOrderExt.al` | Ajout GTIN au report Phys. Invt. Recording. |