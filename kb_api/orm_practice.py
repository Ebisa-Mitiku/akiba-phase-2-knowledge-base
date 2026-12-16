"""
Week 2 Task 6: Django ORM Practice Queries.

Run from the kb_api directory:
    python orm_practice.py
"""

import os
import sys
from pathlib import Path

import django


BASE_DIR = Path(__file__).resolve().parent
if str(BASE_DIR) not in sys.path:
    sys.path.insert(0, str(BASE_DIR))

os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'config.settings')
django.setup()

from django.db.models import Avg, Count, F, Q  # noqa: E402
from documents.models import Category, Document  # noqa: E402


def run_orm_practice() -> None:
    """Execute and display basic and advanced Django ORM queries."""
    print('=== Basic ORM Queries ===')

    # 1. Retrieve all documents
    all_docs = Document.objects.all()
    print(f'1. All documents count: {all_docs.count()}')

    # 2. Retrieve only published documents
    published_docs = Document.objects.filter(is_published=True)
    print(f'2. Published documents count: {published_docs.count()}')

    # 3. Retrieve unpublished documents
    unpublished_docs = Document.objects.filter(is_published=False)
    print(f'3. Unpublished documents count: {unpublished_docs.count()}')

    # 4. Find documents containing the word "Django" in their title
    django_title_docs = Document.objects.filter(title__icontains='Django')
    print(
        f'4. Documents with "Django" in title: {django_title_docs.count()} '
        f'(sample: {list(django_title_docs.values_list("title", flat=True)[:3])})'
    )

    # 5. Retrieve the latest 10 documents
    latest_10_docs = Document.objects.order_by('-created_at', '-id')[:10]
    print(f'5. Latest 10 document IDs: {list(latest_10_docs.values_list("id", flat=True))}')

    # 6. Find documents with more than 100 views
    popular_docs = Document.objects.filter(views__gt=100)
    print(f'6. Documents with > 100 views: {popular_docs.count()}')

    # 7. Retrieve documents belonging to a specific category
    category_docs = Document.objects.filter(category__name='Django Development')
    print(f'7. Documents in "Django Development": {category_docs.count()}')

    # 8. Find documents with zero views
    zero_view_docs = Document.objects.filter(views=0)
    print(f'8. Documents with 0 views: {zero_view_docs.count()}')

    # 9. Count all published documents
    published_count = Document.objects.filter(is_published=True).count()
    print(f'9. Count of published documents: {published_count}')

    # 10. Retrieve categories containing more than 5 documents
    categories_over_5 = Category.objects.annotate(
        doc_count=Count('documents')
    ).filter(doc_count__gt=5)
    print(
        '10. Categories with > 5 documents:',
        list(categories_over_5.values('name', 'doc_count')),
    )

    print('\n=== Advanced ORM Queries ===')

    # 11. Use Q objects to search titles OR document bodies
    q_search = Document.objects.filter(
        Q(title__icontains='Django') | Q(body__icontains='migrations')
    )
    print(f'11. Q object search ("Django" in title OR "migrations" in body): {q_search.count()}')

    # 12. Use F objects to increment document views safely in the database
    sample_doc = Document.objects.order_by('id').first()
    if sample_doc is not None:
        views_before = sample_doc.views
        Document.objects.filter(pk=sample_doc.pk).update(views=F('views') + 1)
        sample_doc.refresh_from_db(fields=['views'])
        print(
            f'12. F() atomic view increment on doc #{sample_doc.pk}: '
            f'{views_before} -> {sample_doc.views}'
        )

    # 13. Use aggregate() to calculate total documents and average views
    stats = Document.objects.aggregate(
        total_documents=Count('id'),
        average_views=Avg('views'),
    )
    avg_views = round(stats['average_views'] or 0, 2)
    print(
        f'13. aggregate() -> total_documents={stats["total_documents"]}, '
        f'average_views={avg_views}'
    )

    # 14. Use annotate() to count documents in each category
    annotated_categories = Category.objects.annotate(
        document_count=Count('documents')
    ).order_by('-document_count')
    print('14. annotate() -> document count per category:')
    for cat in annotated_categories:
        print(f'    - {cat.name}: {cat.document_count}')


if __name__ == '__main__':
    run_orm_practice()
