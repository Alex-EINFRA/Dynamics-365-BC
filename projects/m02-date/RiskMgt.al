codeunit 50114 "M2 Risk Mgt."
{
    procedure UpdateRisk(var Customer: Record Customer)
    var
        RiskSetup: Record "M2 Risk Setup";
    begin
        RiskSetup.Get();
        Customer.CalcFields("Balance (LCY)");

        Customer."M2 Risk Score" := CalculateScore(Customer, RiskSetup);
        Customer."M2 Risk Level" := GetRiskLevel(Customer."M2 Risk Score", RiskSetup);
        Customer.Modify();
    end;

    procedure CalculateOverdueBalance(CustomerNo: Code[20]) Total: Decimal
    var
        CustLedgerEntry: Record "Cust. Ledger Entry";
    begin
        CustLedgerEntry.SetRange("Customer No.", CustomerNo);
        CustLedgerEntry.SetRange(Open, true);
        CustLedgerEntry.SetFilter("Due Date", '<%1', WorkDate());
        CustLedgerEntry.SetAutoCalcFields("Remaining Amt. (LCY)");
        if CustLedgerEntry.FindSet() then
            repeat
                Total += CustLedgerEntry."Remaining Amt. (LCY)";
            until CustLedgerEntry.Next() = 0;
    end;

    // Customer vine cu "Balance (LCY)" deja calculat.
    local procedure CalculateScore(Customer: Record Customer; RiskSetup: Record "M2 Risk Setup"): Integer
    begin
        if Customer."Balance (LCY)" <= 0 then
            exit(0);

        exit(
            UsagePoints(Customer."Balance (LCY)", Customer."M2 Internal Credit Limit", RiskSetup) +
            OverduePoints(Customer."Balance (LCY)", CalculateOverdueBalance(Customer."No."), RiskSetup));
    end;

    local procedure UsagePoints(Balance: Decimal; CreditLimit: Decimal; RiskSetup: Record "M2 Risk Setup"): Integer
    var
        UsagePct: Decimal;
    begin
        if CreditLimit = 0 then
            exit(50);

        UsagePct := Balance / CreditLimit * 100;
        if UsagePct > RiskSetup."Usage High %" then
            exit(50);
        if UsagePct > RiskSetup."Usage Warning %" then
            exit(25);
        exit(0);
    end;

    local procedure OverduePoints(Balance: Decimal; Overdue: Decimal; RiskSetup: Record "M2 Risk Setup"): Integer
    var
        OverduePct: Decimal;
    begin
        OverduePct := Overdue / Balance * 100;
        if OverduePct > RiskSetup."Overdue High %" then
            exit(50);
        if OverduePct > 0 then
            exit(25);
        exit(0);
    end;

    local procedure GetRiskLevel(Score: Integer; RiskSetup: Record "M2 Risk Setup"): Enum "M2 Risk Level"
    begin
        if Score >= RiskSetup."High Score" then
            exit("M2 Risk Level"::High);
        if Score >= RiskSetup."Medium Score" then
            exit("M2 Risk Level"::Medium);
        exit("M2 Risk Level"::Low);
    end;
}
