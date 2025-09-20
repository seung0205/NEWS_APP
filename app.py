from flask import Flask, request, jsonify
import requests
from bs4 import BeautifulSoup
from flask_cors import CORS

app = Flask(__name__)
CORS(app)

@app.route('/')
def index():
    return '''
    <!DOCTYPE html>
    <html lang="en">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Naver News Search</title>
    </head>
    <body>
        <h1>Naver News Search</h1>
        <form action="/search" method="post">
            <label for="keyword">검색어:</label>
            <input type="text" id="keyword" name="keyword" required><br><br>
            <button type="submit">검색</button>
        </form>
        <h2>섹션별 뉴스 검색</h2>
        <form action="/section_search" method="post">
            <label for="section">섹션을 선택하세요:</label>
            <select id="section" name="section">
                <option value="100">정치</option>
                <option value="101">경제</option>
                <option value="102">사회</option>
                <option value="103">생활/문화</option>
                <option value="104">IT/과학</option>
            </select><br><br>
            <button type="submit">검색</button>
        </form>
    </body>
    </html>
    '''

@app.route('/search', methods=['POST'])
def search():
    keyword = request.form['keyword']
    lastpage = 5  # 마지막 페이지 번호를 5으로 고정
    
    results = []
    for i in range(1, lastpage * 10, 10):
        response = requests.get(f"https://search.naver.com/search.naver?where=news&sm=tab_jum&query={keyword}&start={i}")
        html = response.text
        soup = BeautifulSoup(html, 'html.parser')
        links = soup.select('.news_tit')
        for link in links:
            title = link.text
            url = link.attrs['href']
            results.append({'title': title, 'url': url})
    
    return jsonify(results)

@app.route('/section_search', methods=['POST'])
def section_search():
    section_code = request.form['section']
    section_names = {
        '100': '정치',
        '101': '경제',
        '102': '사회',
        '103': '생활/문화',
        '104': 'IT/과학'
    }
    
    url = f'https://news.naver.com/section/{section_code}'
    response = requests.get(url)
    html = response.text
    soup = BeautifulSoup(html, 'html.parser')
    
    results = []
    articles = soup.select('.sa_text_title')
    for article in articles:
        title = article.text.strip()
        article_url = article.attrs['href']
        results.append({'title': title, 'url': article_url})
    
    section_name = section_names.get(section_code, 'Unknown')
    return jsonify({section_name: results})

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000, debug=True)