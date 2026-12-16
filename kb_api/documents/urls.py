from django.urls import path

from . import views

app_name = 'documents'

urlpatterns = [
    path('', views.home_view, name='home'),
    path('documents/unoptimized/', views.unoptimized_documents_view, name='unoptimized_list'),
    path('documents/optimized/', views.optimized_documents_view, name='optimized_list'),
]
