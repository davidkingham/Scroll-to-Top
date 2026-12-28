import { apiInitializer } from "discourse/lib/api";
import ScrollToTop from "../components/scroll-to-top.gjs";

export default apiInitializer((api) => {
  api.renderInOutlet("below-footer", ScrollToTop);
});
