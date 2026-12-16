from django.shortcuts import render

from .models import Document


DOCUMENT_LIST_LIMIT = 100


def _serialize_documents(documents) -> list[dict]:
    """Evaluate related author, category, and tags fields for template display."""
    return [
        {
            'id': doc.id,
            'title': doc.title,
            'author': doc.author.username,
            'category': doc.category.name if doc.category else 'Uncategorized',
            'tags': [tag.name for tag in doc.tags.all()],
            'is_published': doc.is_published,
            'views': doc.views,
        }
        for doc in documents
    ]


def home_view(request):
    """Landing page linking to unoptimized and optimized document views."""
    return render(
        request,
        'documents/home.html',
        {'limit': DOCUMENT_LIST_LIMIT},
    )


def unoptimized_documents_view(request):
    """
    Task 7 Part A: Unoptimized view demonstrating the N+1 query problem.

    Accesses doc.author, doc.category, and doc.tags without select_related()
    or prefetch_related(), causing separate SQL queries per document.
    """
    documents = Document.objects.all()[:DOCUMENT_LIST_LIMIT]
    return render(
        request,
        'documents/document_list.html',
        {
            'mode': 'Unoptimized (N+1 Queries)',
            'rows': _serialize_documents(documents),
        },
    )


def optimized_documents_view(request):
    """
    Task 7 Part B: Optimized view solving the N+1 query problem.

    Uses select_related() for ForeignKeys (author, category) and
    prefetch_related() for the ManyToMany relationship (tags).
    """
    documents = (
        Document.objects
        .select_related('author', 'category')
        .prefetch_related('tags')
        .all()[:DOCUMENT_LIST_LIMIT]
    )
    return render(
        request,
        'documents/document_list.html',
        {
            'mode': 'Optimized (select_related + prefetch_related)',
            'rows': _serialize_documents(documents),
        },
    )
