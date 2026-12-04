from typing import Type

from pyiceberg.schema import Schema
from pyiceberg.types import (
    NestedField,
    StringType,
    TimestampType,
    LongType,
    BooleanType,
    ListType,
)
from pyiceberg.partitioning import PartitionSpec, PartitionField
from pyiceberg.transforms import parse_transform, IdentityTransform
from pyiceberg.table.sorting import SortOrder, SortField
import traceback

class vehicle_list:
    def __init__(self):
        self.__table_name = "vehicle_list"
        self.__schema = Schema(
            NestedField(field_id=1, name="vehicle_sk", field_type=StringType(), required=True),
            NestedField(field_id=2, name="plate_no", field_type=StringType(), required=False),
            NestedField(field_id=3, name="is_placeholder", field_type=BooleanType(), required=False),
            NestedField(field_id=4, name="first_seen_at", field_type=TimestampType(), required=False),
            NestedField(field_id=5, name="last_seen_at", field_type=TimestampType(), required=False),
            NestedField(field_id=6, name="event_count", field_type=LongType(), required=False),
            NestedField(field_id=7, name="active_days", field_type=LongType(), required=False),
            NestedField(field_id=8, name="zones", field_type=ListType(element_id=101, element_type=StringType(), element_required=False), required=False),
            NestedField(field_id=9,  name="vehicle_brands", field_type=ListType(element_id=102, element_type=StringType(), element_required=False), required=False),
            NestedField(field_id=10, name="vehicle_types", field_type=ListType(element_id=103, element_type=StringType(), element_required=False), required=False),
            NestedField(field_id=11, name="council", field_type=StringType(), required=False),
            NestedField(field_id=12, name="source_system", field_type=StringType(), required=False),
            NestedField(field_id=13, name="created_at", field_type=TimestampType(), required=False),
            NestedField(field_id=14, name="updated_at", field_type=TimestampType(), required=False),
            identifier_field_ids=[1, 11],
        )
        self.__partition_spec = PartitionSpec(
            PartitionField(source_id=11, field_id=1000, transform=IdentityTransform(), name="council")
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