from fastapi import APIRouter, BackgroundTasks, Depends, HTTPException, status
from sqlalchemy.orm import Session
from typing import List

from app.api.deps import get_current_user, require_roles, ensure_owner_or_staff
from app.core.Enum import UserRole
from app.db.session import get_db
from app.models.UserEntity import User
from app.models.VehicleEntity import Vehicle
from app.models.VehicleUserEntity import VehicleUser
from app.schemas.ServiceOrderSchema import ServiceOrderCreate, ServiceOrderUpdate, ServiceOrderResponse
from app.services.ServiceOrderService import ServiceOrderService

router = APIRouter()

STAFF_ROLES = (UserRole.admin.value, UserRole.secretary.value, UserRole.mechanic.value)


def _ensure_vehicle_access(db: Session, current_user: User, id_vehiculo: int):
    """Clientes solo pueden consultar órdenes de vehículos donde son Propietario/Conductor."""
    if current_user.rol != UserRole.client:
        return
    linked = (
        db.query(VehicleUser.id)
        .filter(
            VehicleUser.id_vehiculo == id_vehiculo,
            VehicleUser.id_usuario == current_user.id_usuario,
        )
        .first()
    )
    if not linked:
        raise HTTPException(status_code=403, detail="No autorizado")


@router.post("/", response_model=ServiceOrderResponse, status_code=status.HTTP_201_CREATED)
def create_service_order(
    order: ServiceOrderCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(
        require_roles(UserRole.admin.value, UserRole.secretary.value)
    ),
):
    """
    Crea una nueva Orden de Servicio en el taller.
    """
    return ServiceOrderService.create_order(db=db, order_data=order)

@router.get("/", response_model=List[ServiceOrderResponse])
def list_service_orders(
    skip: int = 0,
    limit: int = 100,
    db: Session = Depends(get_db),
    current_user: User = Depends(require_roles(*STAFF_ROLES)),
):
    """
    Lista todas las órdenes de servicio (para el Admin).
    """
    return ServiceOrderService.get_all_orders(db=db, skip=skip, limit=limit)

@router.get("/{id_orden}", response_model=ServiceOrderResponse)
def get_service_order(
    id_orden: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(require_roles(*STAFF_ROLES)),
):
    """
    Obtiene una orden de servicio específica por su ID.
    """
    return ServiceOrderService.get_order(db=db, id_orden=id_orden)

@router.patch("/{id_orden}", response_model=ServiceOrderResponse)
def update_service_order(
    id_orden: int,
    order_update: ServiceOrderUpdate,
    background_tasks: BackgroundTasks,
    db: Session = Depends(get_db),
    current_user=Depends(
        require_roles(UserRole.admin.value, UserRole.secretary.value)
    ),
):
    """
    Actualiza una orden de servicio (Ej: Asignar mecánico, llenar diagnóstico, cambiar estado a Listo).
    """
    return ServiceOrderService.update_order(
        db=db,
        id_orden=id_orden,
        update_data=order_update,
        background_tasks=background_tasks,
    )

@router.get("/vehicle/{placa}", response_model=ServiceOrderResponse)
def get_active_order_by_placa(
    placa: str,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    """
    Endpoint para el Dashboard del Cliente/Conductor.
    Retorna la orden de servicio que está actualmente activa en el taller para esa placa.
    """
    vehicle = db.query(Vehicle).filter(Vehicle.placa == placa.strip().upper()).first()
    if vehicle:
        _ensure_vehicle_access(db, current_user, vehicle.id_vehiculo)
    return ServiceOrderService.get_active_order_by_placa(db=db, placa=placa)

@router.get("/client/{id_usuario}/active", response_model=List[ServiceOrderResponse])
def get_active_orders_by_user(
    id_usuario: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    """
    Endpoint para el Dashboard del Cliente.
    Retorna todas las órdenes de servicio activas vinculadas a los vehículos de un cliente.
    """
    ensure_owner_or_staff(current_user, id_usuario)
    return ServiceOrderService.get_active_orders_by_user(db=db, id_usuario=id_usuario)
