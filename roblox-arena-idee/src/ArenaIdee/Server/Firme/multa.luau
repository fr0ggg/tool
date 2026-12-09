-- MULTA (stella K, sparo): le multe che inseguono e si appiccicano restano. Al primo colpo e poi ogni
-- quarto sopra il nemico svolazza una MULTA gigante con la scadenza: "PAGARE ENTRO... 3, 2, 1". Non paga?
-- "MORA!": la multa si raddoppia, 2, 4, 8 foglietti che gli girano intorno come farfalle (il cerchio e'
-- l'avviso), e poi tutti insieme in picchiata: "SPLAT!", e resta incollato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(255, 245, 190)
	local RED = Color3.fromRGB(220, 50, 50)

	local function fine(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local cP = item.colors[1] or PAPER
		local cR = item.colors[2] or RED
		local c = G.fxColor(item.fx, cR)
		local L = 3
		-- st.at = dove sta il nemico (lo segue finche' non si accende l'avviso), st.dive = picchiata
		local st = { at = S.ground(G.pos(e)), lock = false, r = 0, dive = 0 }
		local big = S.part({ size = Vector3.new(3, 0.1, 4), color = cP, mat = "Fabric", life = 1.2 })
		local band = S.part({ size = Vector3.new(3.02, 0.12, 0.8), color = cR, life = 1.2 })
		local tix = {}
		S.loop(function(dt, t)
			if st.done then
				return false
			end
			if not st.lock and e.alive then
				st.at = S.ground(G.pos(e))
			end
			local top = st.at + UP * 7
			if big.Parent then
				local cf = CFrame.new(top + UP * math.sin(t * 3) * 0.3) * CFrame.Angles(0.3 + math.sin(t * 5) * 0.15, t, 0)
				big.CFrame = cf
				band.CFrame = cf * CFrame.new(0, 0, -1.6)
			end
			local n = #tix
			for i = 1, n do
				local a = t * 3 + i * 2 * math.pi / n
				local p = st.at + Vector3.new(math.cos(a) * st.r, 3 + math.sin(t * 6 + i) * 0.5, math.sin(a) * st.r)
				p = p:Lerp(st.at + UP * 2, st.dive)
				tix[i].CFrame = CFrame.new(p) * CFrame.Angles(math.sin(t * 9 + i) * 0.6, a, 0)
			end
			return true
		end, L)
		S.say(big, "PAGARE ENTRO...", cR, 0.8)
		S.show("count", st.at + UP * 9, { n = 3, tx = "MORA!", c = cR, dur = 1 })
		local function double(n, t0)
			G.after(t0, function()
				if not u.alive or st.done then
					return
				end
				local have = #tix
				for i = have + 1, n do
					tix[i] = S.part({ size = Vector3.new(1.1, 0.06, 1.5), color = (i % 3 == 0) and cR or cP, mat = "Fabric", life = L - t0 })
				end
				S.show("label", st.at + UP * 6, { tx = "x" .. n, c = cR, size = 0.6 + n * 0.06 })
			end, "multa doppia")
		end
		S.seq({
			{ 1, function()
				st.lock = true
				S.fade(big, 0.2)
				S.fade(band, 0.2)
				S.show("label", st.at + UP * 7, { tx = "RADDOPPIA!", c = cR, size = 1.1 })
				S.warn(st.at, 3.5, 1.15, c)
				S.anim(0.3, function(a)
					st.r = 3.5 * S.ease.back(a)
				end)
			end },
			{ 2, function()
				if not u.alive then
					return
				end
				S.anim(0.15, function(a)
					st.dive = a
				end)
			end },
			{ 2.15, function()
				if not u.alive then
					return
				end
				S.show("label", st.at + UP * 5, { tx = "SPLAT!", c = cR, size = 1.4 })
				S.show("props", st.at + UP * 2, { c = cP, n = 8, mode = "cube" })
				local _, list = S.hit(u, st.at, 3.5, 9 * k, { knock = 6, stun = 0.5, fx = item.fx, bag = w })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "sticky", 2)
				end
			end },
			{ 2.5, function()
				st.done = true
				for i = 1, #tix do
					S.fade(tix[i], 0.4)
				end
			end },
		})
		double(1, 1)
		double(2, 1.25)
		double(4, 1.5)
		double(8, 1.75)
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() - (w.moraT or -10) < 3.5 then
				return
			end
			w.moraT = G.now()
			fine(ps, item, w)
		end,
	}
end
