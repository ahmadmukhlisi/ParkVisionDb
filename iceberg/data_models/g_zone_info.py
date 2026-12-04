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

class zone_info:
    def __init__(self):
        self.__table_name = "zone_info"
        self.__schema = Schema(
            NestedField(field_id=1, name="ZONE_NAME", field_type=StringType(), required=False),
            NestedField(field_id=2, name="ZONE_ID", field_type=StringType(), required=False),
            NestedField(field_id=3, name="PARKING_DATE", field_type=TimestampType(), required=False),
            NestedField(field_id=4, name="TOTAL_PARK_CNT_DAY", field_type=IntegerType(), required=False),
            NestedField(field_id=5, name="TOTAL_PATRON_CNT", field_type=IntegerType(), required=False),
            NestedField(field_id=6, name="TOTAL_VISITOR_CNT", field_type=IntegerType(), required=False),
            NestedField(field_id=7, name="TOTAL_PATRON_PCT", field_type=DoubleType(), required=False),
            NestedField(field_id=8, name="TOTAL_VISITOR_PCT", field_type=DoubleType(), required=False),
            NestedField(field_id=9, name="CREATION_DATE", field_type=TimestampType(), required=False),
            NestedField(field_id=10, name="CREATED_BY", field_type=StringType(), required=False),
            NestedField(field_id=11, name="UPDATE_AT", field_type=TimestampType(), required=False),
            NestedField(field_id=12, name="UPDATED_BY", field_type=StringType(), required=False),
            NestedField(field_id=13, name="UPDATE_CNT", field_type=IntegerType(), required=False),
        )
        self.__partition_spec = PartitionSpec(
            PartitionField(source_id=3, field_id=1000, transform=parse_transform("day"), name="datetime")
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

