from datetime import datetime
from typing import List

import bleach
from django.db import transaction
from django.utils.dateparse import parse_datetime
from rest_framework import viewsets
from rest_framework.decorators import api_view
from rest_framework.request import Request
from rest_framework.response import Response

from .models import Article, Book, Volume
from .serializers import ArticleSerializer, BookSerializer, VolumeSerializer


class BookViewSet(viewsets.ModelViewSet):
    queryset = Book.objects.all().order_by("created_at")
    serializer_class = BookSerializer


class VolumeViewSet(viewsets.ModelViewSet):
    queryset = Volume.objects.select_related("book").all().order_by("sort_index", "created_at")
    serializer_class = VolumeSerializer


class ArticleViewSet(viewsets.ModelViewSet):
    queryset = Article.objects.select_related("book", "volume").all().order_by("sort_index", "updated_at")
    serializer_class = ArticleSerializer


def _markdown_to_html(md: str) -> str:
    try:
        from markdown_it import MarkdownIt

        mdx = MarkdownIt()
        rendered = mdx.render(md or "")
    except Exception:
        rendered = md or ""
    # sanitize
    allowed_tags = set(bleach.sanitizer.ALLOWED_TAGS).union({
        "p", "span", "div", "br", "h1", "h2", "h3", "h4", "h5", "h6"
    })
    return bleach.clean(rendered, tags=list(allowed_tags), strip=True)


def _text_to_html(text: str) -> str:
    # 简单用 <p> 包裹并替换换行
    safe = bleach.clean(text or "", strip=True)
    return "".join(f"<p>{line}</p>" for line in safe.splitlines() if line.strip() != "")


@api_view(["POST"])
@transaction.atomic
def backup_articles(request: Request) -> Response:
    payload: List[dict] = request.data if isinstance(request.data, list) else []
    saved = 0
    conflicts = []
    for item in payload:
        client_id = item.get("client_id")
        if not client_id:
            continue

        # upsert Book
        book_data = item.get("book") or {}
        book, _ = Book.objects.get_or_create(client_id=book_data.get("client_id"), defaults={"name": book_data.get("name", "Untitled")})
        if book_data.get("name") and book.name != book_data["name"]:
            book.name = book_data["name"]
            book.save(update_fields=["name", "updated_at"])

        # upsert Volume
        vol_data = item.get("volume") or {}
        volume, _ = Volume.objects.get_or_create(client_id=vol_data.get("client_id"), defaults={"book": book, "name": vol_data.get("name", "卷"), "sort_index": vol_data.get("sort_index", 0)})
        if volume.book_id != book.id:
            volume.book = book
        changed = False
        for field in ("name", "sort_index"):
            if vol_data.get(field) is not None and getattr(volume, field) != vol_data[field]:
                setattr(volume, field, vol_data[field])
                changed = True
        if changed:
            volume.save()

        # upsert Article by client_id
        try:
            art = Article.objects.get(client_id=client_id)
            client_updated = parse_datetime(item.get("updated_at")) or datetime.utcnow()
            if art.updated_at and art.updated_at > client_updated:
                conflicts.append({
                    "client_id": str(client_id),
                    "server": {"updated_at": art.updated_at.isoformat(), "content_html": art.content_html},
                    "client": {"updated_at": item.get("updated_at"), "content_html": item.get("content_html")},
                })
                continue
        except Article.DoesNotExist:
            art = Article(client_id=client_id)

        art.book = book
        art.volume = volume
        art.title = item.get("title", art.title or "Untitled")
        art.type = item.get("type", art.type or Article.TYPE_TXT)
        art.content_raw = item.get("content_raw", "")

        content_html = item.get("content_html")
        if not content_html:
            if art.type == Article.TYPE_MARKDOWN:
                content_html = _markdown_to_html(art.content_raw)
            else:
                content_html = _text_to_html(art.content_raw)
        art.content_html = content_html
        art.word_count = int(item.get("word_count", 0) or 0)
        art.sort_index = int(item.get("sort_index", 0) or 0)
        art.save()
        saved += 1

    if conflicts:
        return Response({"conflicts": conflicts}, status=409)
    return Response({"saved": saved})


@api_view(["GET"])
def snapshot_changes(request: Request) -> Response:
    since_param = request.query_params.get("since")
    qs = Article.objects.select_related("book", "volume").all()
    if since_param:
        dt = parse_datetime(since_param)
        if dt:
            qs = qs.filter(updated_at__gte=dt)
    data = ArticleSerializer(qs, many=True).data
    return Response({"count": len(data), "results": data})


