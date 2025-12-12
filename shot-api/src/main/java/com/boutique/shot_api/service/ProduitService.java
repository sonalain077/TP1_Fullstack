package com.boutique.shot_api.service;

import com.boutique.shot_api.model.Produit;
import com.boutique.shot_api.repository.ProduitRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.util.List;
import java.util.Optional;

@Service // Annotation pour un service Spring
@Transactional
public class ProduitService {

    @Autowired
    private ProduitRepository produitRepository;

    public List<Produit> getAllProduits() {
        return produitRepository.findAll();
    }

    public Optional<Produit> getProduitById(Long id) {
        return produitRepository.findById(id);
    }

    public Produit createProduit(Produit produit) {
        // Vérifier que le prix est positif, sinon lever une exception
        if (produit.getPrix() == null || produit.getPrix() <= 0) {
            throw new IllegalArgumentException("Le prix doit etre positif");
        }

        // Initialiser le stock à 0 si null
        if (produit.getStock() == null) {
            produit.setStock(0);
        }

        return produitRepository.save(produit);
    }

    /**
     * Ajouter du stock à un produit
     */
    public Produit ajouterStock(Long id, Integer quantite) {
        // Vérifier que la quantité est positive
        if (quantite == null || quantite <= 0) {
            throw new IllegalArgumentException("La quantite doit etre positive");
        }

        // Récupérer le produit ou lever une exception si non trouvé
        Produit produit = produitRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Produit non trouve avec l'ID : " + id));

        // Ajouter la quantité au stock actuel
        produit.setStock(produit.getStock() + quantite);

        // Sauvegarder et retourner le produit
        return produitRepository.save(produit);
    }

    /**
     * Retirer du stock (pour une vente)
     */
    public Produit retirerStock(Long id, Integer quantite) {
        // Vérifier que la quantité est positive
        if (quantite == null || quantite <= 0) {
            throw new IllegalArgumentException("La quantite doit etre positive");
        }

        // Récupérer le produit
        Produit produit = produitRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Produit non trouve avec l'ID : " + id));

        // Vérifier que le stock est suffisant, sinon lever IllegalStateException
        if (produit.getStock() < quantite) {
            throw new IllegalStateException("Stock insuffisant. Stock actuel : " + produit.getStock() + ", demande : " + quantite);
        }

        // Retirer la quantité du stock
        produit.setStock(produit.getStock() - quantite);

        // Sauvegarder et retourner
        return produitRepository.save(produit);
    }

    /**
     * Mettre à jour un produit
     */
    public Produit updateProduit(Long id, Produit produitDetails) {
        // Vérifier que le prix est positif
        if (produitDetails.getPrix() != null && produitDetails.getPrix() <= 0) {
            throw new IllegalArgumentException("Le prix doit etre positif");
        }

        Produit produit = produitRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Produit non trouve avec l'ID : " + id));

        produit.setNom(produitDetails.getNom());
        produit.setDescription(produitDetails.getDescription());
        produit.setPrix(produitDetails.getPrix());
        produit.setStock(produitDetails.getStock());
        produit.setActif(produitDetails.isActif());

        return produitRepository.save(produit);
    }

    /**
     * Supprimer un produit
     */
    public void deleteProduit(Long id) {
        if (!produitRepository.existsById(id)) {
            throw new IllegalArgumentException("Produit non trouve avec l'ID : " + id);
        }
        produitRepository.deleteById(id);
    }

    /**
     * Rechercher des produits par nom
     */
    public List<Produit> rechercherParNom(String nom) {
        return produitRepository.findByNomContainingIgnoreCase(nom);
    }

    /**
     * Récupérer les produits disponibles (actifs avec stock > 0)
     */
    public List<Produit> getProduitsDisponibles() {
        return produitRepository.findByActifTrueAndStockGreaterThan(0);
    }

    /**
     * Rechercher des produits par gamme de prix
     */
    public List<Produit> rechercherParPrix(Double min, Double max) {
        if (min < 0 || max < 0 || min > max) {
            throw new IllegalArgumentException("Gamme de prix invalide");
        }
        return produitRepository.findByPrixBetween(min, max);
    }
}
