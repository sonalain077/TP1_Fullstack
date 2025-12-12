package com.boutique.shot_api.repository;

import com.boutique.shot_api.model.Produit;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.util.List;

@Repository
public interface ProduitRepository extends JpaRepository<Produit, Long> {
    // JpaRepository<Produit, Long> : Produit = type d'entité, Long = type de l'ID

    // Méthode pour trouver les produits dont le nom contient un mot-clé
    // (insensible à la casse)
    List<Produit> findByNomContainingIgnoreCase(String motCle);

    // Méthode pour trouver tous les produits actifs
    List<Produit> findByActifTrue();

    // Méthode pour trouver les produits avec un prix <= prixMax
    List<Produit> findByPrixLessThanEqual(Double prixMax);

    // Méthode pour trouver les produits actifs ayant du stock (stock > 0)
    List<Produit> findByActifTrueAndStockGreaterThan(Integer stock);

    // Méthode pour trouver les produits avec un prix entre min et max
    List<Produit> findByPrixBetween(Double min, Double max);
}
