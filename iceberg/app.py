from data_models import *
from pyiceberg.catalog import load_catalog

# SILVER_NAMESPACE = "silver_parkmax"
NAMESPACE = "master"
CATALOG_NAME = "rest_prod"


catalog = load_catalog(CATALOG_NAME)

try:
    # catalog.create_namespace(SILVER_NAMESPACE)
    # catalog.create_namespace(NAMESPACE)

    #silver
    # vehicle_category_dm = vehicle_category()
    # vehicle_daily_summary_dm = vehicle_daily_summary()
    # heatmap_dm = heatmap()
    # vehicle_list_dm = vehicle_list()

    #gold
    # user_profile_dm = user_profile()
    # zone_info_dm = zone_info()
    # blacklist_dm = blacklist()

    # master
    parking_rate_dm = dim_parking_rate() 

    #silver
    # vehicle_category_dm.create_table(catalog, SILVER_NAMESPACE)
    # vehicle_daily_summary_dm.create_table(catalog, SILVER_NAMESPACE)
    # heatmap_dm.create_table(catalog, SILVER_NAMESPACE)

    #gold
    # user_profile_dm.create_table(catalog, GOLD_NAMESPACE)
    # zone_info_dm.create_table(catalog, GOLD_NAMESPACE)
    # blacklist_dm.create_table(catalog, GOLD_NAMESPACE)

    # master
    # vehicle_list_dm.create_table(catalog, NAMESPACE)
    parking_rate_dm.create_table(catalog, NAMESPACE)

except Exception as e:
    print(e)