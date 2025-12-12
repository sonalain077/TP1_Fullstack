package com.boutique.shot_api.model;

import jakarta.persistence.*;
import jakarta.validation.constraints.*;

@Entity // Annotation pour marquer comme entité JPA
@Table(name = "produits") // Nom de la table en base de données
public class Produit {

    @Id // Clé primaire
    @GeneratedValue(strategy = GenerationType.IDENTITY) // Auto-incrément
    private Long id;

    @NotBlank(message = "Le nom est obligatoire")
    @Size(min = 2, max = 100, message = "Le nom doit faire entre 2 et 100 caracteres")
    @Column(nullable = false, length = 100) // Colonne obligatoire, max 100 caractères
    private String nom;

    @Column(length = 500) // Colonne optionnelle, max 500 caractères
    private String description;

    @NotNull(message = "Le prix est obligatoire")
    @Positive(message = "Le prix doit etre positif")
    @Column(nullable = false) // Colonne obligatoire
    private Double prix;

    @NotNull(message = "Le stock est obligatoire")
    @PositiveOrZero(message = "Le stock ne peut pas etre negatif")
    @Column(nullable = false) // Colonne obligatoire
    private Integer stock = 0;

    @Column(nullable = false)
    private boolean actif = true;

    // Relation ManyToOne avec Catégorie
    // @JoinColumn : nom de la colonne FK dans la table produits
    @ManyToOne
    @JoinColumn(name = "categorie_id")
    private Categorie categorie;

    // Constructeur vide (requis par JPA)
    public Produit() {
    }

    // Constructeur avec paramètres (nom, description, prix, stock)
    public Produit(String nom, String description, Double prix, Integer stock) {
        this.nom = nom;
        this.description = description;
        this.prix = prix;
        this.stock = stock;
    }

    // Getters et Setters
    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public String getNom() {
        return nom;
    }

    public void setNom(String nom) {
        this.nom = nom;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public Double getPrix() {
        return prix;
    }

    public void setPrix(Double prix) {
        this.prix = prix;
    }

    public Integer getStock() {
        return stock;
    }

    public void setStock(Integer stock) {
        this.stock = stock;
    }

    public boolean isActif() {
        return actif;
    }

    public void setActif(boolean actif) {
        this.actif = actif;
    }

    public Categorie getCategorie() {
        return categorie;
    }

    public void setCategorie(Categorie categorie) {
        this.categorie = categorie;
    }

    @Override
    public String toString() {
        return "Produit{" +
                "id=" + id +
                ", nom='" + nom + '\'' +
                ", description='" + description + '\'' +
                ", prix=" + prix +
                ", stock=" + stock +
                ", actif=" + actif +
                ", categorieId=" + (categorie != null ? categorie.getId() : null) +
                '}';
    }
}
