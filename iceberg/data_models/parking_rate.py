from typing import Type

from pyiceberg.schema import Schema
from pyiceberg.types import (
    NestedField,
    StringType,
    BooleanType,
    DoubleType,
    TimestamptzType,
    ListType,
)
from pyiceberg.partitioning import PartitionSpec, PartitionField
from pyiceberg.transforms import parse_transform, IdentityTransform
from pyiceberg.table.sorting import SortOrder, SortField
import traceback

class dim_parking_rate:
    def __init__(self):
        self.__table_name = "dim_parking_rate"
        self.__schema = Schema(
            NestedField(field_id=1, name="council_id", field_type=StringType(), required=True),
            NestedField(field_id=2, name="zone_name", field_type=StringType(), required=False),
            NestedField(field_id=3, name="start_operating_hour", field_type=StringType(), required=False),
            NestedField(field_id=4, name="end_operating_hour", field_type=StringType(), required=False),
            NestedField(field_id=5, name="operating_days", required=False,field_type=ListType(element_id=16, element_type=StringType(), element_required=False),),
            NestedField(field_id=6, name="available_2hr_pass", field_type=BooleanType(), required=False),
            NestedField(field_id=7, name="available_week_pass", field_type=BooleanType(), required=False),
            NestedField(field_id=8, name="available_monthly_pass", field_type=BooleanType(), required=False),
            NestedField(field_id=9, name="rate_30_mins", field_type=DoubleType(), required=False),
            NestedField(field_id=10, name="rate_1_hr", field_type=DoubleType(), required=False),
            NestedField(field_id=11, name="rate_day", field_type=DoubleType(), required=False),
            NestedField(field_id=12, name="rate_week", field_type=DoubleType(), required=False),
            NestedField(field_id=13, name="rate_month", field_type=DoubleType(), required=False),
            NestedField(field_id=14, name="created_at", field_type=TimestamptzType(), required=False),
            NestedField(field_id=15, name="updated_at", field_type=TimestamptzType(), required=False),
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
                # partition_spec=self.__partition_spec,
                sort_order=self.__sort_order
            )
            print(f"Table {namespace}.{self.__table_name} created with nested partitions!")
        except Exception as e:
            print(e)
            print(traceback.format_exc())