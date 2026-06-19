tableextension 50104 "Whse. Activity Line Ext" extends "Warehouse Activity Line"
{
    fields
    {
        field(50100; "SO Qty. Ordered"; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = lookup("Sales Line".Quantity
                where("Document Type" = const(Order),
                      "Document No." = field("Source No."),
                      "Line No." = field("Source Line No.")));
            Caption = 'SO Qty. Ordered';
            Editable = false;
        }
    }
}
