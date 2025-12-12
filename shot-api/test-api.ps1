# Script de test de l'API REST - Produits
# Assurez-vous que l'application Spring Boot est démarrée sur le port 8080

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Tests de l'API REST - Produits" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

# 1. Créer un produit (POST)
Write-Host "`n1. Création d'un produit (POST)" -ForegroundColor Yellow
$body = @{
    nom = "Smartphone"
    description = "Test"
    prix = 599.99
    stock = 10
} | ConvertTo-Json

try {
    $response1 = Invoke-WebRequest -Uri "http://localhost:8080/api/produits" `
        -Method POST `
        -ContentType "application/json" `
        -Body $body
    Write-Host "Code HTTP: $($response1.StatusCode)" -ForegroundColor Green
    Write-Host "Réponse: $($response1.Content)" -ForegroundColor White
} catch {
    Write-Host "Erreur: $($_.Exception.Message)" -ForegroundColor Red
}

Start-Sleep -Seconds 1

# 2. Lister tous les produits (GET)
Write-Host "`n2. Liste de tous les produits (GET)" -ForegroundColor Yellow
try {
    $response2 = Invoke-WebRequest -Uri "http://localhost:8080/api/produits" -Method GET
    Write-Host "Code HTTP: $($response2.StatusCode)" -ForegroundColor Green
    Write-Host "Réponse: $($response2.Content)" -ForegroundColor White
} catch {
    Write-Host "Erreur: $($_.Exception.Message)" -ForegroundColor Red
}

Start-Sleep -Seconds 1

# 3. Récupérer le produit avec ID 1 (GET)
Write-Host "`n3. Récupération du produit ID 1 (GET)" -ForegroundColor Yellow
try {
    $response3 = Invoke-WebRequest -Uri "http://localhost:8080/api/produits/1" -Method GET
    Write-Host "Code HTTP: $($response3.StatusCode)" -ForegroundColor Green
    Write-Host "Réponse: $($response3.Content)" -ForegroundColor White
} catch {
    Write-Host "Erreur: $($_.Exception.Message)" -ForegroundColor Red
}

Start-Sleep -Seconds 1

# 4. Tester un ID inexistant (GET)
Write-Host "`n4. Test ID inexistant 999 (GET)" -ForegroundColor Yellow
try {
    $response4 = Invoke-WebRequest -Uri "http://localhost:8080/api/produits/999" -Method GET
    Write-Host "Code HTTP: $($response4.StatusCode)" -ForegroundColor Green
    Write-Host "Réponse: $($response4.Content)" -ForegroundColor White
} catch {
    if ($_.Exception.Response) {
        Write-Host "Code HTTP: $($_.Exception.Response.StatusCode.value__)" -ForegroundColor Red
        Write-Host "Message: Produit non trouvé (404 Not Found)" -ForegroundColor Red
    } else {
        Write-Host "Erreur: $($_.Exception.Message)" -ForegroundColor Red
    }
}

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "Tests terminés!" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

# Réponses aux questions
Write-Host "`n=== RÉPONSES AUX QUESTIONS ===" -ForegroundColor Magenta
Write-Host "Question 6 : Codes de statut HTTP attendus :" -ForegroundColor White
Write-Host "  • Création (POST)       : 201 Created" -ForegroundColor White
Write-Host "  • Liste (GET tous)      : 200 OK" -ForegroundColor White
Write-Host "  • ID existant (GET)     : 200 OK" -ForegroundColor White
Write-Host "  • ID inexistant (GET)   : 404 Not Found" -ForegroundColor White
Write-Host "`nExplications :" -ForegroundColor White
Write-Host "  • 201 Created : Ressource créée avec succès (@ResponseStatus)" -ForegroundColor White
Write-Host "  • 200 OK : Requête réussie, données retournées" -ForegroundColor White
Write-Host "  • 404 Not Found : Ressource non trouvée (orElse(notFound()))" -ForegroundColor White
