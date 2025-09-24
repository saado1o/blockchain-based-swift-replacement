from sqlalchemy import Column, Integer, String, Float, Boolean, DateTime
from sqlalchemy.ext.declarative import declarative_base
from datetime import datetime

Base = declarative_base()

class User(Base):
    __tablename__ = "users"
    id = Column(Integer, primary_key=True)
    username = Column(String, unique=True, nullable=False)
    password = Column(String, nullable=False)
    role = Column(String, nullable=False)

class Transaction(Base):
    __tablename__ = "transactions"
    id = Column(Integer, primary_key=True, index=True)
    sender = Column(String)
    receiver = Column(String)
    sender_bank_id = Column(String)
    receiver_bank_id = Column(String)
    sender_account = Column(String)
    receiver_account = Column(String)
    amount = Column(Float)
    currency = Column(String)
    reference = Column(String)
    status = Column(String, default="PENDING")