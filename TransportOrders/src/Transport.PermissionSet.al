permissionset 50100 "WS Transport"
{
    Caption = 'Workshop Transport';
    Assignable = true;
    Permissions =
        tabledata "WS Transport Order" = RIMD,
        tabledata "WS Transport Order Line" = RIMD,
        tabledata "WS Transport Setup" = RIMD,
        tabledata "WS Transport Log Entry" = RIMD,
        table "WS Transport Order" = X,
        table "WS Transport Order Line" = X,
        table "WS Transport Setup" = X,
        table "WS Transport Log Entry" = X,
        codeunit "WS Transport Order Mgt." = X,
        codeunit "WS Transport Statistics" = X,
        codeunit "WS Carrier API" = X,
        codeunit "WS Freight Calculation" = X,
        page "WS Transport Orders" = X,
        page "WS Transport Order" = X,
        page "WS Transport Order Subform" = X,
        page "WS Transport Setup" = X;
}
