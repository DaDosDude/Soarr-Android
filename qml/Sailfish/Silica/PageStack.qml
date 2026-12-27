import QtQuick

// Silica's page stack: push / pop / replace, pages "attached" to the right of a page (reached with navigateForward
// or a swipe), page status (Activating → Active → Deactivating → Inactive) and busy while a page slides.
Item {
    id: stack
    clip: true

    property var pages: []
    readonly property var currentPage: pages.length ? pages[pages.length - 1] : null
    readonly property int depth: pages.length
    property bool busy: anim.running
    // Pages still sliding out: destroyed (or hidden, for attached pages) when the slide ends
    property var _leaving: []

    function _component(p) {
        if (p && p.createObject) return p
        var c = Qt.createComponent(p)
        if (c.status === Component.Error) {
            console.warn("PageStack: " + c.errorString())
            return null
        }
        return c
    }
    function _create(p, props) {
        var c = _component(p)
        if (!c) return null
        // Qt 5's way: properties the page doesn't have are skipped (SilicaHelper, C++)
        var o = __silica.create(c, stack, props || {})
        if (!o) {
            console.warn("PageStack: can't create " + p + ": " + c.errorString())
            return null
        }
        _prepare(o)
        return o
    }
    function _prepare(o) {
        o.width = Qt.binding(function() { return stack.width })
        o.height = Qt.binding(function() { return stack.height })
        o._stack = stack
    }
    function _setStatus(o, s) { if (o && o.status !== undefined && o.status !== s) o.status = s }

    // Slide `incoming` in (forward) or `outgoing` out (back); immediate: no animation
    // Page tests (tests/page_harness): no slides, every change at once
    readonly property bool _test: typeof __silicaTest !== "undefined" && __silicaTest
    property bool _fromDrag: false            // a swipe ends: the pages slide on from where the finger left them
    function _transition(incoming, outgoing, forward, immediate) {
        anim.complete()
        if (_test) immediate = true
        var fromDrag = _fromDrag
        _fromDrag = false
        if (incoming) { incoming.visible = true; incoming.z = pages.length }
        if (outgoing && !forward) outgoing.z = pages.length + 1
        _setStatus(incoming, PageStatus.Activating)
        _setStatus(outgoing, PageStatus.Deactivating)
        if (immediate || !outgoing || !incoming) {
            if (incoming) incoming.x = 0
            _finish(incoming, outgoing)
            return
        }
        anim.incoming = incoming
        anim.outgoing = outgoing
        anim.forward = forward
        if (!fromDrag) {
            if (forward) incoming.x = stack.width
            else incoming.x = -stack.width * 0.3
        }
        anim.restart()
    }
    function _finish(incoming, outgoing) {
        if (outgoing) {
            outgoing.visible = false
            outgoing.x = 0
            _setStatus(outgoing, PageStatus.Inactive)
        }
        if (incoming) { incoming.x = 0; _setStatus(incoming, PageStatus.Active) }
        var leaving = _leaving
        _leaving = []
        leaving.forEach(function(o) { stack._dispose(o) })
    }
    // A popped page goes away; a page attached to the one below stays (hidden), as in Silica
    function _dispose(o) {
        if (!o) return
        var at = o._attachedPage
        var keptAttached = pages.some(function(p) { return p._attachedPage === o })
        if (keptAttached) { o.visible = false; return }
        if (at && pages.indexOf(at) < 0) at.destroy()
        o.destroy()
    }

    function push(p, props, op) {
        var o = _create(p, props)
        if (!o) return null
        var prev = currentPage
        var a = pages.slice(); a.push(o); pages = a
        _transition(o, prev, true, op === PageStackAction.Immediate || !prev)
        return o
    }
    function pushAttached(p, props) {
        var cur = currentPage
        if (!cur) return null
        if (cur._attachedPage) popAttached()
        var o = _create(p, props)
        if (!o) return null
        o.visible = false
        cur._attachedPage = o
        cur.canNavigateForward = true
        return o
    }
    function popAttached() {
        var cur = currentPage
        if (!cur || !cur._attachedPage) return
        var at = cur._attachedPage
        cur._attachedPage = null
        cur.canNavigateForward = false
        if (pages.indexOf(at) < 0) at.destroy()
    }
    function navigateForward(op) {
        var cur = currentPage
        var at = cur && cur._attachedPage
        if (!at) return null
        var a = pages.slice(); a.push(at); pages = a
        _transition(at, cur, true, op === PageStackAction.Immediate)
        return at
    }
    function navigateBack(op) { if (pages.length > 1) pop(undefined, op) }

    function _popTop(immediate) {
        if (pages.length < 2) return null
        var a = pages.slice()
        var o = a.pop()
        pages = a
        var l = _leaving.slice(); l.push(o); _leaving = l
        _transition(currentPage, o, false, immediate)
        return o
    }
    // pop(): the top page; pop(page): every page above `page`
    function pop(page, op) {
        var immediate = op === PageStackAction.Immediate
        if (page && pages.indexOf(page) >= 0) {
            var at = pages.indexOf(page)
            if (at === pages.length - 1) return null
            // the pages between `page` and the top go at once (unseen); the top one slides off to show `page`
            var top = pages[pages.length - 1]
            var between = pages.slice(at + 1, pages.length - 1)
            var a = pages.slice(0, at + 1); a.push(top); pages = a
            between.forEach(function(o) { stack._setStatus(o, PageStatus.Inactive); stack._dispose(o) })
            return _popTop(immediate)
        }
        return _popTop(immediate)
    }
    function replace(p, props, op) {
        var old = currentPage
        var o = _create(p, props)
        if (!o) return null
        var a = pages.slice()
        if (a.length) a.pop()
        a.push(o)
        pages = a
        if (old) { var l = _leaving.slice(); l.push(old); _leaving = l }
        _transition(o, old, true, op === PageStackAction.Immediate || !old)
        return o
    }
    function clear() {
        anim.complete()
        while (pages.length) {
            var a = pages.slice(); var o = a.pop(); pages = a
            _setStatus(o, PageStatus.Inactive)
            _dispose(o)
        }
    }
    function previousPage(pg) {
        var i = pg ? pages.indexOf(pg) : pages.length - 1
        return i > 0 ? pages[i - 1] : null
    }
    function nextPage(pg) {
        var i = pg ? pages.indexOf(pg) : pages.length - 1
        if (i >= 0 && i < pages.length - 1) return pages[i + 1]
        var p = pg || currentPage
        return p ? p._attachedPage || null : null
    }
    function find(fn) {
        for (var i = pages.length - 1; i >= 0; i--) if (fn(pages[i])) return pages[i]
        return null
    }

    // Back (Android's back button / gesture): a dialog is cancelled, a page popped; false at the bottom page
    function goBack() {
        var cur = currentPage
        if (cur && cur._handleBack && cur._handleBack()) return true
        if (!cur || pages.length < 2 || busy) return pages.length > 1
        if (cur.backNavigation === false) return true
        if (cur.reject && cur._isDialog) cur.reject()
        else pop()
        return true
    }

    // Silica's horizontal swipes: right-to-left to the page attached to this one (Discover, Downloads),
    // left-to-right back (a dialog: cancel). The pages follow the finger; past a third of the width it goes on,
    // else they spring back. Lists that scroll sideways (Discover's rows) take their own swipes first.
    DragHandler {
        id: swipe
        target: null
        yAxis.enabled: false
        enabled: !stack._test
        acceptedDevices: PointerDevice.TouchScreen | PointerDevice.Mouse
        // Takes the swipe over from rows (their tap areas have the touch from the start), except where the finger
        // went down on a list that scrolls sideways: there the swipe stays off (inSideList)
        grabPermissions: PointerHandler.CanTakeOverFromItems | PointerHandler.CanTakeOverFromHandlersOfDifferentType
                         | PointerHandler.ApprovesTakeOverByHandlersOfDifferentType
        // Where the touch started, checked when the swipe first sees it (before it may take over): on a list
        // that scrolls sideways (Discover's rows) the page swipe stays off until the finger lifts
        property bool inSideList: false
        xAxis.enabled: !inSideList
        onGrabChanged: (transition, point) => {
            if (transition === PointerDevice.GrabPassive)
                inSideList = stack._inSideList(point.scenePressPosition)
            else if (transition === PointerDevice.UngrabPassive && !active)
                inSideList = false
        }
        property Item cur: null
        property Item other: null
        property int dir: 0                    // -1: forward (to the attached page), 1: back
        property real lastDx: 0                // the distance while dragging (translation is back at 0 on release)
        function reset() { cur = null; other = null; dir = 0; lastDx = 0; inSideList = false }
        onActiveChanged: {
            if (active) {
                if (anim.running || springBack.running) { reset(); return }
                cur = stack.currentPage
                dir = 0
                return
            }
            if (!cur || !dir) { reset(); return }
            var done = Math.abs(lastDx) > stack.width / 3
            if (done && dir < 0) { stack._fromDrag = true; stack.navigateForward() }
            else if (done && dir > 0) {
                stack._fromDrag = true
                stack.goBack()
                // nothing changed pages (a web page went back in its own history, or the page refused): spring back
                if (stack._fromDrag) { stack._fromDrag = false; done = false }
            }
            if (!done) {
                springBack.cur = cur; springBack.other = other; springBack.dir = dir
                springBack.restart()
            }
            reset()
        }
        onTranslationChanged: {
            if (!active || !cur) return
            var dx = translation.x
            lastDx = dx
            if (!dir) {
                if (dx < 0 && cur._attachedPage && cur.forwardNavigation && cur.canNavigateForward) {
                    dir = -1; other = cur._attachedPage
                } else if (dx > 0 && stack.pages.length > 1 && cur.backNavigation) {
                    dir = 1; other = stack.previousPage(cur)
                } else return
                other.visible = true
                other.z = cur.z + (dir < 0 ? 1 : -1)
            }
            if (dir < 0) {
                dx = Math.min(0, dx)
                other.x = stack.width + dx
                cur.x = dx * 0.3
            } else {
                dx = Math.max(0, dx)
                cur.x = dx
                other.x = -stack.width * 0.3 + dx * 0.3
            }
        }
    }
    function _isSideList(it) {
        if (!it || it.contentX === undefined || !it.interactive) return false
        if (it.orientation !== undefined && it.orientation === ListView.Horizontal) return it.contentWidth > it.width
        return it.flickableDirection === Flickable.HorizontalFlick && it.contentWidth > it.width
    }
    function _inSideList(scenePos) {
        var it = currentPage
        while (it) {
            if (_isSideList(it)) return true
            var p = it.mapFromItem(null, scenePos.x, scenePos.y)
            it = it.childAt(p.x, p.y)
        }
        return false
    }

    ParallelAnimation {
        id: springBack
        property Item cur
        property Item other
        property int dir
        NumberAnimation { target: springBack.cur; property: "x"; to: 0; duration: 180; easing.type: Easing.OutCubic }
        NumberAnimation {
            target: springBack.other; property: "x"
            to: springBack.dir < 0 ? stack.width : -stack.width * 0.3
            duration: 180; easing.type: Easing.OutCubic
        }
        onFinished: if (other && other !== stack.currentPage) { other.visible = false; other.x = 0 }
    }

    ParallelAnimation {
        id: anim
        property Item incoming
        property Item outgoing
        property bool forward
        NumberAnimation {
            target: anim.incoming; property: "x"; to: 0
            duration: 220; easing.type: Easing.OutCubic
        }
        NumberAnimation {
            target: anim.outgoing; property: "x"
            to: anim.forward ? -stack.width * 0.3 : stack.width
            duration: 220; easing.type: Easing.OutCubic
        }
        onFinished: stack._finish(incoming, outgoing)
    }
}
