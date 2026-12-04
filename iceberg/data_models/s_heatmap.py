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

class heatmap:
    def __init__(self):
        self.__table_name = "heatmap"
        self.__schema = Schema(
            NestedField(field_id=1, name="ZONE_NAME", field_type=StringType(), required=False),
            NestedField(field_id=2, name="G1", field_type=DoubleType(), required=False),
            NestedField(field_id=3, name="G2", field_type=DoubleType(), required=False),
            NestedField(field_id=4, name="G3", field_type=DoubleType(), required=False),
            NestedField(field_id=5, name="G4", field_type=DoubleType(), required=False),
            NestedField(field_id=6, name="G5", field_type=DoubleType(), required=False),
            NestedField(field_id=7, name="G6", field_type=DoubleType(), required=False),
            NestedField(field_id=8, name="G7", field_type=DoubleType(), required=False),
            NestedField(field_id=9, name="G8", field_type=DoubleType(), required=False),
            NestedField(field_id=10, name="G9", field_type=DoubleType(), required=False),
            NestedField(field_id=11, name="G10", field_type=DoubleType(), required=False),
            NestedField(field_id=12, name="G11", field_type=DoubleType(), required=False),
            NestedField(field_id=13, name="G12", field_type=DoubleType(), required=False),
            NestedField(field_id=14, name="G13", field_type=DoubleType(), required=False),
            NestedField(field_id=15, name="G14", field_type=DoubleType(), required=False),
            NestedField(field_id=16, name="G15", field_type=DoubleType(), required=False),
            NestedField(field_id=17, name="G16", field_type=DoubleType(), required=False),
            NestedField(field_id=18, name="G17", field_type=DoubleType(), required=False),
            NestedField(field_id=19, name="G18", field_type=DoubleType(), required=False),
            NestedField(field_id=20, name="G19", field_type=DoubleType(), required=False),
            NestedField(field_id=21, name="G20", field_type=DoubleType(), required=False),
            NestedField(field_id=22, name="G21", field_type=DoubleType(), required=False),
            NestedField(field_id=23, name="G22", field_type=DoubleType(), required=False),
            NestedField(field_id=24, name="G23", field_type=DoubleType(), required=False),
            NestedField(field_id=25, name="G24", field_type=DoubleType(), required=False),
            NestedField(field_id=26, name="G25", field_type=DoubleType(), required=False),
            NestedField(field_id=27, name="G26", field_type=DoubleType(), required=False),
            NestedField(field_id=28, name="G27", field_type=DoubleType(), required=False),
            NestedField(field_id=29, name="G28", field_type=DoubleType(), required=False),
            NestedField(field_id=30, name="G29", field_type=DoubleType(), required=False),
            NestedField(field_id=31, name="G30", field_type=DoubleType(), required=False),
            NestedField(field_id=32, name="G31", field_type=DoubleType(), required=False),
            NestedField(field_id=33, name="G32", field_type=DoubleType(), required=False),
            NestedField(field_id=34, name="G33", field_type=DoubleType(), required=False),
            NestedField(field_id=35, name="G34", field_type=DoubleType(), required=False),
            NestedField(field_id=36, name="G35", field_type=DoubleType(), required=False),
            NestedField(field_id=37, name="G36", field_type=DoubleType(), required=False),
            NestedField(field_id=38, name="G37", field_type=DoubleType(), required=False),
            NestedField(field_id=39, name="G38", field_type=DoubleType(), required=False),
            NestedField(field_id=40, name="G39", field_type=DoubleType(), required=False),
            NestedField(field_id=41, name="G40", field_type=DoubleType(), required=False),
            NestedField(field_id=42, name="G41", field_type=DoubleType(), required=False),
            NestedField(field_id=43, name="G42", field_type=DoubleType(), required=False),
            NestedField(field_id=44, name="G43", field_type=DoubleType(), required=False),
            NestedField(field_id=45, name="G44", field_type=DoubleType(), required=False),
            NestedField(field_id=46, name="G45", field_type=DoubleType(), required=False),
            NestedField(field_id=47, name="G46", field_type=DoubleType(), required=False),
            NestedField(field_id=48, name="G47", field_type=DoubleType(), required=False),
            NestedField(field_id=49, name="G48", field_type=DoubleType(), required=False),
            NestedField(field_id=50, name="G49", field_type=DoubleType(), required=False),
            NestedField(field_id=51, name="G50", field_type=DoubleType(), required=False),
            NestedField(field_id=52, name="CREATION_DATE", field_type=TimestampType(), required=False),
            NestedField(field_id=53, name="CREATED_BY", field_type=StringType(), required=False),
        )
        self.__partition_spec = PartitionSpec(
            PartitionField(source_id=52, field_id=1000, transform=parse_transform("day"), name="datetime")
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