page 50100 "WS Transport Orders"
{
    Caption = 'Transport Orders';
    PageType = List;
    SourceTable = "WS Transport Order";
    CardPageId = "WS Transport Order";
    ApplicationArea = All;
    UsageCategory = Lists;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Orders)
            {
                field("No."; Rec."No.")
                {
                }
                field("Customer No."; Rec."Customer No.")
                {
                }
                field("Customer Name"; Rec."Customer Name")
                {
                }
                field("Order Date"; Rec."Order Date")
                {
                }
                field("Transport Type"; Rec."Transport Type")
                {
                }
                field(Status; Rec.Status)
                {
                }
                field("Freight Amount"; Rec."Freight Amount")
                {
                }
            }
        }
    }
}
