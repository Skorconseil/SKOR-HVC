reportextension 50101 "PhysInvOrderExt" extends "Phys. Invt. Recording"
{
    dataset
    {
        add("Phys. Invt. Record Line")
        {
            column(GTIN; GetItemGTIN("Item No."))
            {
            }
        }
    }

    local procedure GetItemGTIN(ItemNo: Code[20]): Code[14]
    var
        Item: Record Item;
    begin
        if Item.Get(ItemNo) then
            exit(Item.GTIN);
        exit('');
    end;
}
