"""Astra OS Personal Net Worth Tracker API foundation.

The MVP remains browser-only. This service defines the production API boundary
that will later be connected to PostgreSQL and authentication.
"""
from datetime import date
from decimal import Decimal
from typing import Literal
from uuid import UUID

from fastapi import FastAPI
from pydantic import BaseModel, Field

app = FastAPI(title="Astra OS — Net Worth API", version="0.1.0")

AssetCategory = Literal["cash", "mutual_fund", "stock", "bond_fd", "gold", "real_estate", "insurance", "other"]
LiabilityCategory = Literal["home_loan", "vehicle_loan", "personal_loan", "education_loan", "credit_card", "other"]

class Asset(BaseModel):
    id: UUID
    name: str
    category: AssetCategory
    current_value: Decimal = Field(ge=0)
    is_liquid: bool = False

class Liability(BaseModel):
    id: UUID
    name: str
    category: LiabilityCategory
    outstanding_value: Decimal = Field(ge=0)

class NetWorthSnapshot(BaseModel):
    snapshot_date: date
    total_assets: Decimal
    total_liabilities: Decimal
    net_worth: Decimal

@app.get("/health")
def health() -> dict[str, str]:
    return {"status": "ok", "service": "net-worth-api"}

@app.get("/api/v1/net-worth/demo", response_model=NetWorthSnapshot)
def demo_snapshot() -> NetWorthSnapshot:
    """Temporary contract endpoint; replace with authenticated DB query."""
    assets = Decimal("850000")
    liabilities = Decimal("225000")
    return NetWorthSnapshot(
        snapshot_date=date.today(),
        total_assets=assets,
        total_liabilities=liabilities,
        net_worth=assets - liabilities,
    )
