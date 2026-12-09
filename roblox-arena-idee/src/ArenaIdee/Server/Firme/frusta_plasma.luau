-- FRUSTA AL PLASMA (stella L, melee): le frustate lunghissime restano. Al primo colpo e poi ogni quattro
-- prendi la mira con calma, come un artigliere. Prima frustata: "UN PO' CORTA!", schiocca per terra davanti
-- al nemico. Seconda: "UN PO' LUNGA!", schiocca dietro di lui. Ogni volta il cerchio avvisa dove arriva.
-- Terza: "GIUSTA!": la punta di plasma schiocca proprio su di lui con un gran botto di luce che lo
-- sbalza via e lo lascia stordito.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 90, 200)
	local CYAN = Color3.fromRGB(70, 200, 255)
	local N = 10

	local function bracket(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 35)
		if not (e and u.root) then
			return
		end
		w.forcellaT = G.now() + 2.8
		local k = S.mul(item)
		local c1 = item.colors[1] or PINK
		local c2 = G.fxColor(item.fx, item.colors[2] or CYAN)
		local L = 2.7
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local segs = {}
		for i = 1, N do
			segs[i] = S.part({ size = Vector3.new(0.35, 0.35, 1), color = (i % 2 == 0) and c2 or c1, neon = true, transp = 1, life = L })
		end
		-- la frusta: una curva dalla mano al bersaglio, che si allunga (ext) e si alza a meta' (arc)
		local st = { to = P, ext = 0, arc = 0 }
		local function curve(a)
			local h = u.root.Position + UP * 1.2
			local m = (h + st.to) / 2 + UP * st.arc
			local p1 = h:Lerp(m, a)
			local p2 = m:Lerp(st.to, a)
			return p1:Lerp(p2, a)
		end
		S.loop(function()
			if not (segs[1].Parent and u.alive and u.root) then
				return false
			end
			for i = 1, N do
				local a0 = (i - 1) / N * st.ext
				local a1 = i / N * st.ext
				local p, q = curve(a0), curve(a1)
				local len = (q - p).Magnitude
				segs[i].Transparency = (st.ext > 0.01) and 0.05 or 1
				if len > 0.05 then
					segs[i].Size = Vector3.new(0.35, 0.35, len + 0.1)
					segs[i].CFrame = CFrame.lookAt((p + q) / 2, q)
				end
			end
			return true
		end, L)
		local function lash(to, at, line, big)
			G.after(at - 0.6, function()
				S.warn(to, big and 3.4 or 2.6, 0.6, big and c1 or c2)
				S.say(u.model, line, big and c1 or c2, 0.6)
			end, "frusta mira")
			G.after(at - 0.25, function()
				if not (u.alive and segs[1].Parent) then
					return
				end
				st.to = to
				S.anim(0.25, function(a)
					st.ext = a
					st.arc = 6 * (1 - a) + 1
				end, function()
					if not u.alive then
						return
					end
					S.show("label", to + UP * (big and 6 or 4), { tx = big and "GIUSTA!" or "CRACK!", c = big and c1 or c2, size = big and 1.4 or 0.8 })
					if big then
						S.fx("nova", { c = c2, pos = to, r = 3.4 })
						S.shake(to, 0.5)
						S.hit(u, to, 3.4, 9 * k, { knock = 16, up = 8, stun = 0.5, fx = item.fx, bag = w })
					else
						S.fx("pop", { c = c2, pos = to, r = 1.5 })
						S.hit(u, to, 2.6, 3 * k, { knock = 6, fx = item.fx, bag = w })
					end
					S.anim(0.2, function(a)
						st.ext = 1 - a
					end)
				end)
			end, "frusta schiocco")
		end
		lash(S.ground(P - d * 4), 0.7, "UN PO' CORTA!", false)
		lash(S.ground(P + d * 4), 1.45, "UN PO' LUNGA!", false)
		G.after(1.6, function()
			if e.alive then
				P = S.ground(G.pos(e))
			end
		end, "frusta mira finale")
		lash(P, 2.2, "...GIUSTA!", true)
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.forcellaT or 0) then
				return
			end
			bracket(ps, item, w)
		end,
	}
end
