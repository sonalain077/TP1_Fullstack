package com.boutique.shot_api.model;

import com.fasterxml.jackson.annotation.JsonIgnore;
import jakarta.persistence.*;
import jakarta.validation.constraints.*;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "categories")
public class Categorie {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @NotBlank(message = "Le nom de la categorie est obligatoire")
    @Size(min = 2, max = 100, message = "Le nom doit faire entre 2 et 100 caracteres")
    @Column(nullable = false, unique = true, length = 100)
    private String nom;

    @Size(max = 500, message = "La description ne peut pas depasser 500 caracteres")
    @Column(length = 500)
    private String description;

    // Relation OneToMany avec Produit
    // mappedBy = "categorie" : le champ dans Produit qui possède la FK
    // @JsonIgnore : évite la récursion infinie lors de la sérialisation JSON
    @OneToMany(mappedBy = "categorie", cascade = CascadeType.ALL)
    @JsonIgnore
    private List<Produit> produits = new ArrayList<>();

    // Constructeur vide (requis par JPA)
    public Categorie() {
    }

    // Constructeur avec paramètres
    public Categorie(String nom, String description) {
        this.nom = nom;
        this.description = description;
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

    public List<Produit> getProduits() {
        return produits;
    }

    public void setProduits(List<Produit> produits) {
        this.produits = produits;
    }

    // Méthode utilitaire pour ajouter un produit
    public void addProduit(Produit produit) {
        produits.add(produit);
        produit.setCategorie(this);
    }

    // Méthode utilitaire pour retirer un produit
    public void removeProduit(Produit produit) {
        produits.remove(produit);
        produit.setCategorie(null);
    }

    @Override
    public String toString() {
        return "Categorie{" +
                "id=" + id +
                ", nom='" + nom + '\'' +
                ", description='" + description + '\'' +
                '}';
    }
}
