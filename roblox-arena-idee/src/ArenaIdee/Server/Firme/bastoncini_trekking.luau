-- BASTONCINI DA TREKKING (stella P, melee): i due colpi di punta "toc toc" restano. Al primo colpo e poi
-- ogni quarto i bastoncini diventano TELESCOPICI: uno alla volta si allungano verso il nemico un pezzo per
-- volta, "CLIC! CLIC! CLIC!" (il cerchio e' l'avviso), e gli picchiettano la rotella in pancia: "TOC!".
-- Poi "SICURA SBLOCCATA!": tutti e due si accorciano di colpo e riscattano fuori insieme, "TOOONG!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(190, 195, 205)
	local BLACK = Color3.fromRGB(35, 35, 40)

	local function poles(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.poleT = G.now() + 3.4
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or STEEL
		local cG = item.colors[2] or BLACK
		local c = G.fxColor(item.fx, Color3.fromRGB(120, 220, 255))
		local P = S.ground(G.pos(e))
		local L = 3.2
		local set = {}
		for j = 1, 2 do
			local p = { segs = {}, len = 1.5 }
			for i = 1, 3 do
				p.segs[i] = S.part({ shape = "Cylinder", size = Vector3.new(1, 0.5 - i * 0.1, 0.5 - i * 0.1), color = (i == 1) and cG or cS, mat = "Metal", life = L })
			end
			p.disc = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1.2, 1.2), color = cG, life = L })
			set[j] = p
		end
		S.loop(function()
			if not set[1].disc.Parent then
				return false
			end
			local me = G.pos(u)
			local d = G.flatDir(me, P)
			if d.Magnitude < 0.1 then
				d = Vector3.new(0, 0, -1)
			end
			local side = Vector3.new(-d.Z, 0, d.X)
			for j = 1, 2 do
				local p = set[j]
				local A = me + UP * 1.5 + side * (j == 1 and 1.2 or -1.2)
				local B = P + UP * 1.2 + side * (j == 1 and 0.4 or -0.4)
				local dirv = (B - A).Unit
				local len = p.len
				for i = 1, 3 do
					local a0 = len * (i - 1) / 3 * 0.92
					local a1 = len * i / 3
					local m = A + dirv * ((a0 + a1) / 2)
					p.segs[i].Size = Vector3.new(math.max(0.3, a1 - a0 + 0.3), p.segs[i].Size.Y, p.segs[i].Size.Z)
					p.segs[i].CFrame = CFrame.lookAt(m, m + dirv) * CFrame.Angles(0, math.pi / 2, 0)
				end
				local tip = A + dirv * (len - 0.4)
				p.disc.CFrame = CFrame.lookAt(tip, tip + dirv) * CFrame.Angles(0, math.pi / 2, 0)
			end
			return u.alive
		end, L)
		local function full()
			local me = G.pos(u)
			return math.max(2, (P - me).Magnitude + 0.5)
		end
		-- un bastoncino che si allunga a scatti e picchietta
		local function poke(j, t0)
			G.after(t0, function()
				if not u.alive then
					return
				end
				S.warn(P, 3.4, 0.7, c)
				for i = 1, 3 do
					G.after((i - 1) * 0.22, function()
						local p = set[j]
						local from = p.len
						local to = full() * (0.25 + i * 0.25)
						S.anim(0.1, function(a)
							p.len = from + (to - from) * a
						end)
						S.show("label", G.pos(u) + UP * (3 + i * 0.6), { tx = "CLIC!", c = cS, size = 0.6 })
					end, "bastoncini clic")
				end
			end, "bastoncini allunga")
			G.after(t0 + 0.75, function()
				if not u.alive then
					return
				end
				set[j].len = full()
				S.show("label", P + UP * 5, { tx = "TOC!", c = cS, size = 1 })
				S.hit(u, P, 3.4, 5 * k, { knock = 6, fx = item.fx, bag = bag })
			end, "bastoncini toc")
		end
		S.say(G.pos(u) + UP * 5, "ALLUNGA!", cS, 0.6)
		poke(1, 0.05)
		poke(2, 0.9)
		G.after(1.75, function()
			if not u.alive then
				return
			end
			S.say(G.pos(u) + UP * 5, "SICURA SBLOCCATA!", cG, 0.7)
			S.warn(P, 4.5, 0.7, c)
			for j = 1, 2 do
				local p = set[j]
				local from = p.len
				S.anim(0.25, function(a)
					p.len = from + (1.5 - from) * a
				end)
			end
		end, "bastoncini sblocca")
		G.after(2.5, function()
			if not u.alive then
				return
			end
			for j = 1, 2 do
				local p = set[j]
				S.anim(0.1, function(a)
					p.len = 1.5 + (full() + 1 - 1.5) * a
				end)
			end
			S.show("label", P + UP * 7, { tx = "TOOONG!", c = c, size = 1.4 })
			S.show("ring", P + UP, { c = c, r = 6, n = 2 })
			S.hit(u, P, 4.5, 8 * k, { knock = 30, up = 10, fx = item.fx, bag = bag })
		end, "bastoncini tong")
		G.after(2.9, function()
			for j = 1, 2 do
				for i = 1, 3 do
					S.fade(set[j].segs[i], 0.25)
				end
				S.fade(set[j].disc, 0.25)
			end
		end, "bastoncini fine")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.poleT or 0) then
				return
			end
			G.after(0.1, function()
				poles(ps, item, w)
			end, "bastoncini_trekking")
		end,
	}
end
