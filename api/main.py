"""API REST do Pet Shop (CMP2304 - P4).

Os dados ficam em memória no servidor: somem quando a API é reiniciada.

Rodar:
    uvicorn main:app --reload
Documentação interativa:
    http://localhost:8000/docs
"""

from threading import Lock

from fastapi import FastAPI, HTTPException, Response, status
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, Field, field_validator

app = FastAPI(title="Pet Shop API", version="1.0.0")

# Liberado para qualquer origem para o app Flutter rodar no navegador
# (flutter run -d chrome) durante o desenvolvimento. Em produção, restrinja.
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["GET", "POST", "PUT", "DELETE"],
    allow_headers=["Content-Type"],
)


class PetIn(BaseModel):
    """Corpo aceito no cadastro e na edição."""

    nome: str = Field(..., max_length=100, examples=["Bidu"])
    especie: str = Field(..., max_length=100, examples=["Cão"])
    tutor: str = Field(..., max_length=100, examples=["Ana"])

    @field_validator("nome", "especie", "tutor")
    @classmethod
    def nao_vazio(cls, valor: str) -> str:
        valor = valor.strip()
        if not valor:
            raise ValueError("campo obrigatório (não pode ser vazio ou só espaços)")
        return valor


class Pet(PetIn):
    id: int


_pets: dict[int, Pet] = {}
_proximo_id = 1
_lock = Lock()


def _buscar(pet_id: int) -> Pet:
    pet = _pets.get(pet_id)
    if pet is None:
        raise HTTPException(status_code=404, detail="Registro não encontrado")
    return pet


@app.get("/pets", response_model=list[Pet])
def listar_pets() -> list[Pet]:
    return list(_pets.values())


@app.get("/pets/{pet_id}", response_model=Pet)
def obter_pet(pet_id: int) -> Pet:
    return _buscar(pet_id)


@app.post("/pets", response_model=Pet, status_code=status.HTTP_201_CREATED)
def criar_pet(dados: PetIn) -> Pet:
    global _proximo_id
    with _lock:
        pet = Pet(id=_proximo_id, **dados.model_dump())
        _pets[pet.id] = pet
        _proximo_id += 1
    return pet


@app.put("/pets/{pet_id}", response_model=Pet)
def atualizar_pet(pet_id: int, dados: PetIn) -> Pet:
    with _lock:
        _buscar(pet_id)
        pet = Pet(id=pet_id, **dados.model_dump())
        _pets[pet_id] = pet  # substitui: edição não cria duplicata
    return pet


@app.delete("/pets/{pet_id}", status_code=status.HTTP_204_NO_CONTENT)
def excluir_pet(pet_id: int) -> Response:
    with _lock:
        _buscar(pet_id)
        del _pets[pet_id]
    return Response(status_code=status.HTTP_204_NO_CONTENT)
