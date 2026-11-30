codeunit 50102 "WS Carrier API"
{
    // REFACTOR 5: the API key travels through this codeunit as Text.
    // It can be read in the debugger and it comes from a plain table field.
    // Move it to isolated storage and use SecretText from storage to the HTTP header.
    procedure SendOrder(TransportOrder: Record "WS Transport Order"): Boolean
    var
        TransportSetup: Record "WS Transport Setup";
        Client: HttpClient;
        Content: HttpContent;
        ContentHeaders: HttpHeaders;
        Response: HttpResponseMessage;
        Payload: JsonObject;
        ApiKey: Text;
        Body: Text;
    begin
        TransportSetup.Get();
        TransportSetup.TestField("Carrier API URL");
        ApiKey := GetApiKey();

        Payload.Add('orderNo', TransportOrder."No.");
        Payload.Add('customerNo', TransportOrder."Customer No.");
        Payload.Add('transportType', Format(TransportOrder."Transport Type"));
        Payload.Add('weightKg', TransportOrder."Total Weight (kg)");
        Payload.Add('distanceKm', TransportOrder."Distance (km)");
        Payload.WriteTo(Body);

        Content.WriteFrom(Body);
        Content.GetHeaders(ContentHeaders);
        if ContentHeaders.Contains('Content-Type') then
            ContentHeaders.Remove('Content-Type');
        ContentHeaders.Add('Content-Type', 'application/json');

        Client.DefaultRequestHeaders().Add('Authorization', 'Bearer ' + ApiKey);
        if not Client.Post(TransportSetup."Carrier API URL", Content, Response) then
            exit(false);
        exit(Response.IsSuccessStatusCode());
    end;

    local procedure GetApiKey(): Text
    var
        TransportSetup: Record "WS Transport Setup";
    begin
        TransportSetup.Get();
        TransportSetup.TestField("Carrier API Key");
        exit(TransportSetup."Carrier API Key");
    end;
}
