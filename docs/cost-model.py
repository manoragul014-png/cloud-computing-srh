"""Gross list-price costing (Python stdlib, no free allowances or discounts)."""
import json
from decimal import Decimal
from pathlib import Path

def main():
    cfg = json.loads(Path(__file__).with_name("cost-inputs.json").read_text(), parse_float=Decimal)
    assert cfg["free_allowances"] == 0
    totals = []
    for scenario in cfg["scenarios"]:
        print("\n" + scenario["name"])
        total = Decimal(0)
        for row in scenario["rows"]:
            quantity, rate = Decimal(row["usage"]), Decimal(row["rate"])
            assert quantity >= 0 and rate >= 0
            cost = quantity * rate
            total += cost
            print(f'{row["service"]:48} {quantity:>20.8f} {row["unit"]:20} x {rate} = ${cost:.6f}')
        reserve = total * cfg["reserve_fraction"]
        planned = total + reserve
        totals.append((total, planned))
        print(f"Gross: ${total:.2f}; reserve: ${reserve:.2f}; budgeted: ${planned:.2f}; average: ${planned / scenario['shippers']:.2f}")
        if scenario["budget"] is not None:
            cap = Decimal(scenario["budget"])
            print(f"Cap: ${cap:.2f}; headroom: ${cap-planned:.2f}; {'PASS' if planned < cap else 'FAIL'}")
    print(f"26th shipper gross: ${totals[2][0]-totals[1][0]:.2f}; incl reserve: ${totals[2][1]-totals[1][1]:.2f}")

if __name__ == "__main__":
    main()
