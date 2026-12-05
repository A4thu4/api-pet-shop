from fastapi.testclient import TestClient

import main

client = TestClient(main.app)


def setup_function():
    main._pets.clear()
    main._proximo_id = 1


def test_crud_completo():
    r = client.post("/pets", json={"nome": " Bidu ", "especie": "Cão", "tutor": "Ana"})
    assert r.status_code == 201
    assert r.json() == {"id": 1, "nome": "Bidu", "especie": "Cão", "tutor": "Ana"}

    r = client.get("/pets")
    assert r.status_code == 200
    assert len(r.json()) == 1

    r = client.put("/pets/1", json={"nome": "Rex", "especie": "Cão", "tutor": "Ana"})
    assert r.status_code == 200
    assert r.json()["nome"] == "Rex"
    assert len(client.get("/pets").json()) == 1  # edição não duplica

    r = client.delete("/pets/1")
    assert r.status_code == 204
    assert client.get("/pets").json() == []


def test_valida_campos_vazios_ou_so_espacos():
    r = client.post("/pets", json={"nome": "   ", "especie": "Cão", "tutor": "Ana"})
    assert r.status_code == 422
    r = client.post("/pets", json={"nome": "Bidu", "especie": "", "tutor": "Ana"})
    assert r.status_code == 422
    r = client.post("/pets", json={"nome": "Bidu", "especie": "Cão"})
    assert r.status_code == 422
    assert client.get("/pets").json() == []


def test_registro_inexistente_retorna_404():
    assert client.get("/pets/99").status_code == 404
    assert client.put("/pets/99", json={"nome": "A", "especie": "B", "tutor": "C"}).status_code == 404
    assert client.delete("/pets/99").status_code == 404
