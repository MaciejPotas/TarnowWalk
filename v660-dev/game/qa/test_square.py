"""Audit measured edits against the live build. A shared edge stays pending."""
import json
import unittest

CONTACTS = {"D651": 4, "D655": 8, "112A": 4, "D88E": 11, "D88C": 12,
            "DB86": 11, "E0D4": 11, "D88F": 9, "DD3F": 30,
            "E190": 12, "DE03": 21}
CUTS = {"Krotka foundations": 11, "removed awning": 404, "Batorego screen triangles": 84,
        "square balconies": {"D88C": 1310, "D88E": 584}}


def check_square(log, samples):
    for key, expected in CUTS.items():
        prefix = "TW660 " + key + " "
        line, = [s for s in log.splitlines() if s.startswith(prefix)]
        if json.loads(line[len(prefix):]) != expected:
            raise ValueError(("unexpected triangle selection", key))
    for key, count in CONTACTS.items():
        point = samples[key]
        if (point["issues"] or point["unverified_edges"] or
                not point["ground"] == point["samples"] == point["direct_contacts"] == count):
            raise ValueError(("lost direct contact", key))
    house = samples["DECB"]
    if (house["issues"] or house["ground"] != 9 or house["samples"] != 9 or
            not set(house["unverified_edges"]) <= {9, 10, 12} or
            house["direct_contacts"] + len(house["unverified_edges"]) != 9):
        raise ValueError("lost Krakowska 53 frontage or new unverified edge")
    short = samples["D773"]
    if (short["issues"] or short["ground"] != 18 or short["samples"] != 18 or
            not set(short["unverified_edges"]) <= {12, 13, 14} or
            len(set(short["unverified_edges"])) != len(short["unverified_edges"]) or
            short["direct_contacts"] + len(short["unverified_edges"]) != 18):
        raise ValueError("lost Krotka 6 wall or foundation")
    return dict(cuts=CUTS, direct=sum(CONTACTS.values()),
                unresolved_D773=short["unverified_edges"],
                unresolved_DECB=house["unverified_edges"])


class TestSquare(unittest.TestCase):
    def setUp(self):
        self.log = "\n".join("TW660 " + k + " " + json.dumps(v) for k, v in CUTS.items())
        self.samples = {k: dict(ground=n, samples=n, direct_contacts=n, unverified_edges=[], issues=[])
                        for k, n in CONTACTS.items()}
        self.samples["DECB"] = dict(ground=9, samples=9, direct_contacts=6,
                                    unverified_edges=[9, 10, 12], issues=[])

        self.samples["D773"] = dict(ground=18, samples=18, direct_contacts=15,
                                    unverified_edges=[12, 13, 14], issues=[])

    def test_missing_foundation(self):
        for edge in [2, 6, 10, 11, 12, 15]:
            with self.subTest(edge=edge), self.assertRaises(ValueError):
                self.samples["D773"].update(direct_contacts=14, unverified_edges=[12, 13, 14, edge])
                check_square(self.log, self.samples)

    def test_hotel_and_loading_apron(self):
        for name in ["DD3F", "E190", "DE03", "D88F"]:
            with self.subTest(name=name), self.assertRaises(ValueError):
                self.samples[name]["direct_contacts"] -= 1
                try:
                    check_square(self.log, self.samples)
                finally:
                    self.samples[name]["direct_contacts"] += 1

    def test_return_pending_edges(self):
        result = check_square(self.log, self.samples)
        self.assertEqual(result["unresolved_DECB"], [9, 10, 12])
        self.assertEqual(result["direct"], 133)
        self.assertEqual(result["unresolved_D773"], [12, 13, 14])

    def test_covered_by_neighbor(self):
        self.samples["D88E"].update(direct_contacts=10, unverified_edges=[3])
        with self.assertRaises(ValueError):
            check_square(self.log, self.samples)

    def test_wrong_side_of_krakowska(self):
        self.samples["DECB"]["unverified_edges"] = [7, 10, 12]
        with self.assertRaises(ValueError):
            check_square(self.log, self.samples)

    def test_legacy_triangles_retained(self):
        for number in ("404", "84", "1310", "584"):
            with self.subTest(count=number), self.assertRaises(ValueError):
                check_square(self.log.replace(number, "0"), self.samples)

    def test_duplicate_call(self):
        with self.assertRaises(ValueError):
            check_square(self.log + "\n" + self.log, self.samples)
