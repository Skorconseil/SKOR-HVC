permissionset 50107 "SKOR DELETE MULTI SO"
{
    Assignable = true;
    Caption = 'Suppr. multiple cmdes vente', Locked = false;

    Permissions =
        codeunit "Delete Multiple Sales Orders" = X,
        tabledata "Sales Header" = RD,
        tabledata "Sales Line" = RD;
}
