pageextension 50105 "Sales Order List Ext" extends "Sales Order List"
{
    actions
    {
        addlast(processing)
        {
            action(DeleteSelectedOrders)
            {
                ApplicationArea = All;
                Caption = 'Delete Selected Orders';
                ToolTip = 'Supprime les commandes de vente sélectionnées après confirmation. Les commandes bloquantes (expédiées, facturées, approbation active) sont ignorées avec le message d''erreur correspondant.';
                Image = DeleteRow;
                AccessByPermission = codeunit "Delete Multiple Sales Orders" = X;

                trigger OnAction()
                var
                    SelectedSalesHeader: Record "Sales Header";
                    DeleteMultipleSalesOrders: Codeunit "Delete Multiple Sales Orders";
                begin
                    CurrPage.SetSelectionFilter(SelectedSalesHeader);
                    DeleteMultipleSalesOrders.DeleteSelected(SelectedSalesHeader);
                end;
            }
        }
    }
}
