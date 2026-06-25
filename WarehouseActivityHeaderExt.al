tableextension 50106 "Warehouse Activity Header Ext" extends "Warehouse Activity Header"
{
    fields
    {
        field(50101; "SO Customer Name"; Text[100])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("Sales Header"."Sell-to Customer Name"
                where("Document Type" = const(Order),
                      "No." = field("Source No.")));
            Caption = 'SO Customer Name';
            Editable = false;
        }
    }
}