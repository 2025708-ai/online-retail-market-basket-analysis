import pandas as pd
import time
from mlxtend.frequent_patterns import apriori, fpgrowth


def run_apriori(basket, min_support):
    return apriori(
        basket,
        min_support=min_support,
        use_colnames=True
    )


def run_fp_growth(basket, min_support):
    return fpgrowth(
        basket,
        min_support=min_support,
        use_colnames=True
    )


def run_eclat(transactions, min_support):
    min_count = int(min_support * len(transactions))

    vertical_data = {}

    for tid, transaction in enumerate(transactions):
        for item in set(transaction):
            vertical_data.setdefault(item, set()).add(tid)

    frequent_itemsets = []

    items = {
        item: tids
        for item, tids in vertical_data.items()
        if len(tids) >= min_count
    }

    def eclat_recursive(prefix, items):
        item_list = list(items.items())

        for i, (item, tids) in enumerate(item_list):
            new_itemset = prefix + [item]
            support = len(tids) / len(transactions)

            frequent_itemsets.append({
                "support": support,
                "itemsets": frozenset(new_itemset)
            })

            suffix = {}

            for next_item, next_tids in item_list[i + 1:]:
                intersected_tids = tids & next_tids

                if len(intersected_tids) >= min_count:
                    suffix[next_item] = intersected_tids

            eclat_recursive(new_itemset, suffix)

    eclat_recursive([], items)

    return pd.DataFrame(frequent_itemsets)


def measure_time(algorithm_name, function):
    start_time = time.perf_counter()
    result = function()
    end_time = time.perf_counter()

    return {
        "Algorithm": algorithm_name,
        "Execution Time (seconds)": round(end_time - start_time, 4),
        "Number of Frequent Itemsets": len(result)
    }