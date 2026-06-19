codeunit 50106 "Delete Multiple Sales Orders"
{
    procedure DeleteSelected(var SalesHeader: Record "Sales Header")
    var
        OrderToDelete: Record "Sales Header";
        DocNosToDelete: List of [Code[20]];
        DocNo: Code[20];
        SelectionCount: Integer;
        DeletedCount: Integer;
        ErrorDetails: Text;
        CurrentErrorText: Text;
        ConfirmMsg: Text;
    begin
        SelectionCount := SalesHeader.Count();

        if SelectionCount = 0 then begin
            Message('Aucune commande sélectionnée.');
            exit;
        end;

        ConfirmMsg := StrSubstNo(
            'Voulez-vous supprimer les %1 commande(s) de vente sélectionnée(s) ?',
            SelectionCount);

        if not Confirm(ConfirmMsg, false) then
            exit;

        // LockTimeout(false) est retiré : on gère les verrous via retry ci-dessous

        // Étape 1 : collecter les numéros AVANT toute suppression
        // pour fermer le curseur FindSet et éviter les conflits de verrou
        if SalesHeader.FindSet() then
            repeat
                DocNosToDelete.Add(SalesHeader."No.");
            until SalesHeader.Next() = 0;

        // Étape 2 : supprimer via Get() sur chaque numéro collecté
        DeletedCount := 0;
        ErrorDetails := '';

        foreach DocNo in DocNosToDelete do begin
            if OrderToDelete.Get(OrderToDelete."Document Type"::Order, DocNo) then begin
                if TryDeleteSalesOrder(OrderToDelete) then
                    DeletedCount += 1
                else begin
                    CurrentErrorText := GetLastErrorText();
                    ErrorDetails += StrSubstNo(
                        '\- Commande %1 : %2',
                        DocNo,
                        CurrentErrorText);
                end;
            end;
        end;

        if ErrorDetails = '' then
            Message('%1 commande(s) supprimée(s) avec succès.', DeletedCount)
        else
            Message(
                '%1 commande(s) supprimée(s) avec succès.\' +
                '\Commandes non supprimées :%2',
                DeletedCount,
                ErrorDetails);
    end;

    /// <summary>
    /// Tente la suppression d'une commande de vente via Delete(true).
    /// LockTimeout(false) garantit un échec immédiat en cas de verrou concurrent
    /// (évite l'attente ~1 min native de BC sur Sales Header Archive).
    /// </summary>
    [TryFunction]
    local procedure TryDeleteSalesOrder(var SalesHeader: Record "Sales Header")
    begin
        LockTimeout(false);
        SalesHeader.Delete(true);
    end;
}
