from datetime import datetime
from typing import Any

from fastapi import APIRouter, Depends, Query, status
from sqlalchemy.orm import Session

from app.api.deps import get_current_user
from app.db.session import get_db
from app.models.NotificationEntity import AppNotification
from app.models.UserEntity import User
from app.schemas.NotificationSchema import NotificationResponse

router = APIRouter()


def _serialize(notification: AppNotification) -> NotificationResponse:
    return NotificationResponse(
        id=notification.id,
        type=notification.type,
        title=notification.title,
        body=notification.body,
        data=notification.data if isinstance(notification.data, dict) else None,
        is_read=bool(notification.is_read),
        created_at=notification.created_at,
    )


@router.get("/", response_model=list[NotificationResponse])
def list_notifications(
    skip: int = Query(default=0, ge=0),
    limit: int = Query(default=50, ge=1, le=100),
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    rows = (
        db.query(AppNotification)
        .filter(AppNotification.user_id == current_user.id_usuario)
        .order_by(AppNotification.created_at.desc(), AppNotification.id.desc())
        .offset(skip)
        .limit(limit)
        .all()
    )
    return [_serialize(row) for row in rows]


@router.get("/unread-count")
def get_unread_count(
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    count = (
        db.query(AppNotification)
        .filter(
            AppNotification.user_id == current_user.id_usuario,
            AppNotification.is_read.is_(False),
        )
        .count()
    )
    return {"count": count}


@router.patch("/read-all")
def mark_all_as_read(
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    updated = (
        db.query(AppNotification)
        .filter(
            AppNotification.user_id == current_user.id_usuario,
            AppNotification.is_read.is_(False),
        )
        .update({"is_read": True}, synchronize_session=False)
    )
    db.commit()
    return {"updated_count": updated}


@router.patch("/{notification_id}/read", response_model=NotificationResponse)
def mark_as_read(
    notification_id: int,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    notification = (
        db.query(AppNotification)
        .filter(
            AppNotification.id == notification_id,
            AppNotification.user_id == current_user.id_usuario,
        )
        .first()
    )
    if not notification:
        from fastapi import HTTPException

        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Notificación no encontrada",
        )

    notification.is_read = True
    db.commit()
    db.refresh(notification)
    return _serialize(notification)
