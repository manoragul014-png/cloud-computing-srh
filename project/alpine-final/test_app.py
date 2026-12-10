
import unittest
from transform import normalize


class Tests(unittest.TestCase):

    def setUp(self):
        self.event = dict(
            shipper_id="SHP01",
            mode="ocean",
            event_id="e",
            shipment_id="s",
            lane="NLRTM-USHOU",
            planned_arrival="2026-12-10T12:00:00Z",
            actual_arrival="2026-12-10T11:59:00Z"
        )

    def test_early(self):
        self.assertTrue(normalize(self.event)["on_time"])

    def test_exact_arrival(self):
        event = dict(
            self.event,
            actual_arrival="2026-12-10T12:00:00Z"
        )
        self.assertTrue(normalize(event)["on_time"])

    def test_within_24_hours(self):
        event = dict(
            self.event,
            actual_arrival="2026-12-11T00:00:00Z"
        )
        self.assertTrue(normalize(event)["on_time"])

    def test_exactly_24_hours_late(self):
        event = dict(
            self.event,
            actual_arrival="2026-12-11T12:00:00Z"
        )
        self.assertTrue(normalize(event)["on_time"])

    def test_more_than_24_hours_late(self):
        event = dict(
            self.event,
            actual_arrival="2026-12-11T12:00:01Z"
        )
        self.assertFalse(normalize(event)["on_time"])

    def test_other_customer(self):
        self.assertIsNone(
            normalize(dict(self.event, shipper_id="SHP02"))
        )

    def test_air(self):
        self.assertIsNone(
            normalize(dict(self.event, mode="air"))
        )

    def test_missing(self):
        with self.assertRaises(ValueError):
            normalize(dict(self.event, lane=""))

    def test_missing_timezone(self):
        with self.assertRaises(ValueError):
            normalize(dict(
                self.event,
                actual_arrival="2026-12-10T12:00:00"
            ))


if __name__ == "__main__":
    unittest.main()
