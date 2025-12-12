package com.boutique.shot_api.service;

import com.boutique.shot_api.model.Categorie;
import com.boutique.shot_api.repository.CategorieRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.util.List;
import java.util.Optional;

@Service
@Transactional
public class CategorieService {

    @Autowired
    private CategorieRepository categorieRepository;

    public List<Categorie> getAllCategories() {
        return categorieRepository.findAll();
    }

    public Optional<Categorie> getCategorieById(Long id) {
        return categorieRepository.findById(id);
    }

    public Optional<Categorie> getCategorieByNom(String nom) {
        return categorieRepository.findByNom(nom);
    }

    public Categorie createCategorie(Categorie categorie) {
        // Vérifier que le nom est unique
        if (categorieRepository.existsByNom(categorie.getNom())) {
            throw new IllegalArgumentException("Une categorie avec ce nom existe deja");
        }

        return categorieRepository.save(categorie);
    }

    public Categorie updateCategorie(Long id, Categorie categorieDetails) {
        Categorie categorie = categorieRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Categorie non trouvee avec l'ID : " + id));

        // Vérifier l'unicité du nom si modifié
        if (!categorie.getNom().equals(categorieDetails.getNom()) &&
            categorieRepository.existsByNom(categorieDetails.getNom())) {
            throw new IllegalArgumentException("Une categorie avec ce nom existe deja");
        }

        categorie.setNom(categorieDetails.getNom());
        categorie.setDescription(categorieDetails.getDescription());

        return categorieRepository.save(categorie);
    }

    public void deleteCategorie(Long id) {
        if (!categorieRepository.existsById(id)) {
            throw new IllegalArgumentException("Categorie non trouvee avec l'ID : " + id);
        }
        categorieRepository.deleteById(id);
    }
}
