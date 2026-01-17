from fastapi import FastAPI, HTTPException, Depends
from sqlalchemy.orm import Session
from pydantic import BaseModel
from typing import List

from database import SessionLocal, engine
from models import Person
from fastapi.middleware.cors import CORSMiddleware

# Création DB
Person.metadata.create_all(bind=engine)

app = FastAPI()

# CORS (Flutter)
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Dependency DB
def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()

# Schéma Pydantic
class PersonCreate(BaseModel):
    nom: str
    prenom: str
    telephone: str

class PersonResponse(PersonCreate):
    id: int

    class Config:
        orm_mode = True

# 🔹 POST /personnes
@app.post("/personnes", response_model=PersonResponse)
def add_person(person: PersonCreate, db: Session = Depends(get_db)):
    if not person.nom or not person.prenom or not person.telephone:
        raise HTTPException(status_code=400, detail="Tous les champs sont obligatoires")

    existing = db.query(Person).filter(
        Person.telephone == person.telephone
    ).first()

    if existing:
        raise HTTPException(
            status_code=400,
            detail="Numéro de téléphone déjà existant"
        )

    new_person = Person(
        nom=person.nom,
        prenom=person.prenom,
        telephone=person.telephone
    )

    db.add(new_person)
    db.commit()
    db.refresh(new_person)
    return new_person

# 🔹 GET /personnes
@app.get("/personnes", response_model=List[PersonResponse])
def get_persons(db: Session = Depends(get_db)):
    return db.query(Person).all()

# 🔹 GET /personnes/{id}
@app.get("/personnes/{id}", response_model=PersonResponse)
def get_person(id: int, db: Session = Depends(get_db)):
    person = db.query(Person).filter(Person.id == id).first()
    if not person:
        raise HTTPException(status_code=404, detail="Contact non trouvé")
    return person

# 🔹 DELETE /personnes/{id}
@app.delete("/personnes/{id}")
def delete_person(id: int, db: Session = Depends(get_db)):
    person = db.query(Person).filter(Person.id == id).first()
    if not person:
        raise HTTPException(status_code=404, detail="Contact non trouvé")

    db.delete(person)
    db.commit()
    return {"message": "Contact supprimé"}
