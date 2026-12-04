from typing import Type

from pyiceberg.schema import Schema
from pyiceberg.types import (
    TimestampType,    
    StringType,    
    NestedField,
    IntegerType,
    DecimalType,
    DoubleType
)
from pyiceberg.partitioning import PartitionSpec, PartitionField
from pyiceberg.transforms import parse_transform, IdentityTransform
from pyiceberg.table.sorting import SortOrder, SortField
import traceback

class vehicle_category:
    def __init__(self):
        self.__table_name = "vehicle_category"
        self.__schema = Schema(
            NestedField(field_id=1, name="VEHICLEID", field_type=StringType(), required=False),
            NestedField(field_id=2, name="VEHICLE_CTGRY", field_type=StringType(), required=False),
            NestedField(field_id=3, name="TOTAL_PARK_DAY", field_type=IntegerType(), required=False),
            NestedField(field_id=4, name="DWELL_TIME", field_type=DoubleType(), required=False),
            NestedField(field_id=5, name="PARKING_SESSION", field_type=StringType(), required=False),
            NestedField(field_id=6, name="ZONE_NAME", field_type=StringType(), required=False),
            NestedField(field_id=7, name="CREATION_DATE", field_type=TimestampType(), required=False),
            NestedField(field_id=8, name="CREATED_BY", field_type=StringType(), required=False),
        )
        self.__partition_spec = PartitionSpec(
            PartitionField(source_id=7, field_id=1000, transform=parse_transform("day"), name="datetime")
        )
        self.__sort_order = SortOrder(
            SortField(source_id=1, transform=IdentityTransform())  
        )
        self.__table = None

    def create_table(self, catalog, namespace):
        try:
            catalog.create_table(
                identifier = f"{namespace}.{self.__table_name}",
                schema = self.__schema,
                partition_spec=self.__partition_spec,
                sort_order=self.__sort_order
            )
            print(f"Table {namespace}.{self.__table_name} created with nested partitions!")
        except Exception as e:
            print(e)
            print(traceback.format_exc())