package com.boutique.shot_api.controller;

import com.boutique.shot_api.model.Produit;
import com.boutique.shot_api.service.ProduitService;
import jakarta.validation.Valid;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import java.util.List;

@RestController
@RequestMapping("/api/produits")
public class ProduitController {

    @Autowired
    private ProduitService produitService;

    // GET /api/produits - Récupérer tous les produits
    @GetMapping
    public List<Produit> getAllProduits() {
        return produitService.getAllProduits();
    }

    // GET /api/produits/{id} - Récupérer un produit par ID
    @GetMapping("/{id}")
    public ResponseEntity<Produit> getProduitById(@PathVariable Long id) {
        return produitService.getProduitById(id)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    // POST /api/produits - Créer un nouveau produit
    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public Produit createProduit(@Valid @RequestBody Produit produit) {
        return produitService.createProduit(produit);
    }

    // PUT /api/produits/{id} - Modifier un produit
    @PutMapping("/{id}")
    public ResponseEntity<Produit> updateProduit(
            @PathVariable Long id,
            @Valid @RequestBody Produit produitDetails) {
        try {
            Produit updated = produitService.updateProduit(id, produitDetails);
            return ResponseEntity.ok(updated);
        } catch (IllegalArgumentException e) {
            return ResponseEntity.notFound().build();
        }
    }

    // DELETE /api/produits/{id} - Supprimer un produit
    @DeleteMapping("/{id}")
    public ResponseEntity<Void> deleteProduit(@PathVariable Long id) {
        try {
            produitService.deleteProduit(id);
            return ResponseEntity.noContent().build();
        } catch (IllegalArgumentException e) {
            return ResponseEntity.notFound().build();
        }
    }

    // ========== ENDPOINTS DE GESTION DU STOCK ==========

    // PATCH /api/produits/{id}/stock/ajouter?quantite=x - Ajouter du stock
    @PatchMapping("/{id}/stock/ajouter")
    public ResponseEntity<Produit> ajouterStock(
            @PathVariable Long id,
            @RequestParam Integer quantite) {
        try {
            Produit produit = produitService.ajouterStock(id, quantite);
            return ResponseEntity.ok(produit);
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().build();
        }
    }

    // PATCH /api/produits/{id}/stock/retirer?quantite=x - Retirer du stock
    @PatchMapping("/{id}/stock/retirer")
    public ResponseEntity<Produit> retirerStock(
            @PathVariable Long id,
            @RequestParam Integer quantite) {
        try {
            Produit produit = produitService.retirerStock(id, quantite);
            return ResponseEntity.ok(produit);
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().build();
        } catch (IllegalStateException e) {
            return ResponseEntity.status(HttpStatus.CONFLICT).build();
        }
    }

    // ========== ENDPOINTS DE RECHERCHE ==========

    // GET /api/produits/recherche?nom=xxx - Recherche par nom
    @GetMapping("/recherche")
    public List<Produit> rechercherParNom(@RequestParam String nom) {
        return produitService.rechercherParNom(nom);
    }

    // GET /api/produits/disponibles - Produits actifs en stock
    @GetMapping("/disponibles")
    public List<Produit> getProduitsDisponibles() {
        return produitService.getProduitsDisponibles();
    }

    // GET /api/produits/prix?min=x&max=y - Produits par gamme de prix
    @GetMapping("/prix")
    public List<Produit> rechercherParPrix(
            @RequestParam Double min,
            @RequestParam Double max) {
        try {
            return produitService.rechercherParPrix(min, max);
        } catch (IllegalArgumentException e) {
            return List.of(); // Retourne une liste vide si gamme invalide
        }
    }
}
