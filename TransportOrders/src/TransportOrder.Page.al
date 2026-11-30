page 50101 "WS Transport Order"
{
    // REFACTOR 4: this page relies on implicit with. Fields and methods of Rec
    // are used without the Rec. prefix. Fix it and switch on NoImplicitWith in app.json.
    Caption = 'Transport Order';
    PageType = Card;
    SourceTable = "WS Transport Order";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General)
            {
                Caption = 'General';

                field("No."; "No.")
                {
                }
                field("Customer No."; "Customer No.")
                {
                }
                field("Customer Name"; "Customer Name")
                {
                }
                field("Order Date"; "Order Date")
                {
                }
                field("Transport Type"; "Transport Type")
                {
                }
                field("Distance (km)"; "Distance (km)")
                {
                }
                field("Legacy Priority"; "Legacy Priority")
                {
                }
                field(Status; Status)
                {
                    StyleExpr = StatusStyle;
                }
            }
            part(Lines; "WS Transport Order Subform")
            {
                SubPageLink = "Order No." = field("No.");
            }
            group(Totals)
            {
                Caption = 'Totals';

                field("Total Weight (kg)"; "Total Weight (kg)")
                {
                }
                field("Freight Amount"; "Freight Amount")
                {
                }
                field("Planned Delivery Date"; "Planned Delivery Date")
                {
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Release)
            {
                Caption = 'Release';
                Image = ReleaseDoc;

                trigger OnAction()
                var
                    TransportOrderMgt: Codeunit "WS Transport Order Mgt.";
                begin
                    TransportOrderMgt.Release("No.");
                    CurrPage.Update(false);
                end;
            }
            action(Reopen)
            {
                Caption = 'Reopen';
                Image = ReOpen;

                trigger OnAction()
                var
                    TransportOrderMgt: Codeunit "WS Transport Order Mgt.";
                begin
                    TransportOrderMgt.ReopenOrder(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(SendToCarrier)
            {
                Caption = 'Send to Carrier';
                Image = SendTo;

                trigger OnAction()
                var
                    CarrierAPI: Codeunit "WS Carrier API";
                begin
                    TestField(Status, Status::Released);
                    if CarrierAPI.SendOrder(Rec) then
                        Message('Order %1 was sent to the carrier.', "No.")
                    else
                        Error('Order %1 could not be sent to the carrier.', "No.");
                end;
            }
            action(CustomerStatistics)
            {
                Caption = 'Customer Statistics';
                Image = Statistics;

                trigger OnAction()
                var
                    TransportStatistics: Codeunit "WS Transport Statistics";
                begin
                    Message('Total freight for customer %1: %2\Open orders: %3\Heaviest item on this order: %4',
                        "Customer No.",
                        TransportStatistics.GetCustomerFreightTotal("Customer No."),
                        TransportStatistics.CustomerHasOpenOrders("Customer No."),
                        TransportStatistics.GetHeaviestItemDescription("No."));
                end;
            }
        }
        area(Promoted)
        {
            actionref(Release_Promoted; Release)
            {
            }
            actionref(Reopen_Promoted; Reopen)
            {
            }
            actionref(SendToCarrier_Promoted; SendToCarrier)
            {
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        if Status = Status::Open then
            StatusStyle := 'Standard'
        else
            StatusStyle := 'Favorable';
    end;

    var
        StatusStyle: Text;
}
