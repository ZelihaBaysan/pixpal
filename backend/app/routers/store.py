from fastapi import APIRouter, HTTPException, Depends
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.database import get_db
from app.models import Purchase, User
from app.schemas import StoreItem, PurchaseVerifyRequest, PurchaseResponse, StoreItemsResponse
from app.utils.auth import get_current_user_token


router = APIRouter()


_items: list[StoreItem] = [
    StoreItem(id="heal_instant", name="Instant Heal", description="Instantly restore character's health to 100%", price=1.99, currency="USD", category="health"),
    StoreItem(id="energy_boost", name="Energy Boost", description="Restore character's energy to 100%", price=0.99, currency="USD", category="energy"),
    StoreItem(id="cute_costume", name="Cute Costume", description="A adorable outfit for your character", price=4.99, currency="USD", category="cosmetic"),
    StoreItem(id="premium_package", name="Premium Package", description="Unlock all features and get bonus items", price=9.99, currency="USD", category="special"),
]


@router.get("/items", response_model=StoreItemsResponse)
async def list_items():
    return StoreItemsResponse(items=_items)


@router.post("/purchase/verify", response_model=PurchaseResponse)
async def verify_purchase(
    req: PurchaseVerifyRequest,
    db: AsyncSession = Depends(get_db),
    sub: str = Depends(get_current_user_token),
):
    user = await db.scalar(select(User).where(User.email == sub))
    exists = await db.scalar(select(Purchase).where(Purchase.receipt == req.receipt))
    if exists:
        raise HTTPException(status_code=409, detail="Receipt already used")
    # NOTE: gerçek doğrulama burada yapılmalı (Google/Apple)
    purchase = Purchase(user_id=user.id, item_id=req.item_id, receipt=req.receipt, status="success")
    db.add(purchase)
    await db.commit()
    return PurchaseResponse(success=True, message="Purchase verified successfully")


