const amazonScraper = require('amazon-buddy');

async function getProductReviews(params) {
  try{
    const reviews = await amazonScraper.reviews(params)
    console.log(reviews);
    return reviews;
  }catch(error){
    console.log(error);
  }
}
// * https://github.com/drawrowfly/amazon-product-api#options
var params = {
  asin: 'B01GW3H3U8',
    number: 50,
    filetype:'csv'
}

getProductReviews(params);
