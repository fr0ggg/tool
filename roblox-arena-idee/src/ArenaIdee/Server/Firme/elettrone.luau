-- ELETTRONE (stella L, shoot): gli elettroni a zig zag che trovano sempre il bersaglio restano. Al primo
-- colpo e poi ogni quattro un elettrone si mette a essere DAPPERTUTTO: attorno al nemico ne sfarfallano sei
-- copie che saltellano a caso, "SONO OVUNQUE!" (il cerchio e' l'avviso). Poi sopra cala una LENTE gigante:
-- "TI HO VISTO!". Appena viene guardato l'elettrone deve decidersi e le sei copie si schiantano tutte nello
-- stesso punto, proprio sul nemico: "ZAP!", e lui resta tutto frizzante.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(70, 170, 255)
	local WHITE = Color3.fromRGB(235, 245, 255)
	local BRASS = Color3.fromRGB(190, 150, 70)
	local N = 6

	local function cloud(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		w.eBusy = G.now() + 3
		local k = S.mul(item)
		local cE = item.colors[1] or BLUE
		local c = G.fxColor(item.fx, cE)
		G.after(0.15, function()
			if not (u.alive and u.root) then
				return
			end
			local e = S.enemy(u, 55)
			local P = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 14))
			local C = P + UP * 2.5
			local L = 2.3
			local dots = {}
			for i = 1, N do
				dots[i] = { p = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = (i % 2 == 0) and c or (item.colors[2] or WHITE), neon = true, life = L }), at = C, to = C }
			end
			local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 6, 6), color = BRASS, mat = "Metal", life = L, transp = 1 })
			local lens = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 5.4, 5.4), color = Color3.fromRGB(190, 230, 255), transp = 1, life = L })
			local st = { r = 4, hop = 0, lensH = 18, collapse = 0, seen = false }
			S.loop(function(dt, t)
				if not dots[1].p.Parent then
					return false
				end
				st.hop = st.hop - dt
				if st.hop <= 0 then
					-- salti a caso: ogni copia sceglie un posto nuovo nella nuvola
					st.hop = 0.12
					for i = 1, N do
						local a = math.random() * math.pi * 2
						local v = Vector3.new(math.cos(a), (math.random() - 0.5) * 0.9, math.sin(a)) * (st.r * (0.5 + math.random() * 0.5))
						dots[i].at = dots[i].p.Position
						dots[i].to = C + v
					end
				end
				local f = 1 - st.hop / 0.12
				for i = 1, N do
					local p = dots[i].at:Lerp(dots[i].to, f):Lerp(C, st.collapse)
					dots[i].p.CFrame = CFrame.new(p)
					if not st.seen then
						dots[i].p.Transparency = (math.random() < 0.3) and 0.7 or 0.1
					else
						dots[i].p.Transparency = 0
					end
				end
				local top = P + UP * st.lensH
				rim.CFrame = CFrame.new(top) * CFrame.Angles(0, 0, math.pi / 2)
				lens.CFrame = CFrame.new(top) * CFrame.Angles(0, 0, math.pi / 2)
				return t < L
			end, L)
			S.say(C + UP * 2, "SONO OVUNQUE!", c, 0.7)
			S.show("glyphs", C, { tx = "e-", c = c, n = 8, mode = "spin" })
			S.warn(P, 3.5, 1.0, c)
			S.seq({
				{ 0.45, function()
					rim.Transparency = 0
					lens.Transparency = 0.6
					S.anim(0.35, function(a)
						st.lensH = 18 - 10 * S.ease.out(a)
					end)
				end },
				{ 0.8, function()
					st.seen = true
					st.r = 1.5
					S.say(P + UP * 10, "TI HO VISTO!", BRASS, 0.5)
					S.show("spot", P, { c = Color3.fromRGB(255, 250, 210), r = 3, dur = 0.4 })
					S.anim(0.2, function(a)
						st.collapse = a * a
					end)
				end },
				{ 1.0, function()
					if not u.alive then
						return
					end
					S.show("label", C + UP * 4, { tx = "ZAP!", c = c, size = 1.4 })
					S.fx("bolt", { c = c, from = P + UP * 8, to = C })
					S.fx("nova", { c = c, pos = C, r = 3.5 })
					local _, list = S.hit(u, P, 3.5, 9 * k, { knock = 10, up = 6, stun = 0.5, fx = item.fx, bag = w })
					for i = 1, #(list or {}) do
						if list[i].u.model then
							S.show("sparkle", list[i].u.model, { c = c, n = 5 })
						end
					end
					for i = 1, N do
						S.fade(dots[i].p, 0.3)
					end
				end },
				{ 1.4, function()
					S.say(P + UP * 9, "MISURATO!", BRASS, 0.5)
					S.anim(0.4, function(a)
						st.lensH = 8 + 10 * a
					end)
					S.fade(rim, 0.4)
					S.fade(lens, 0.4)
				end },
			})
		end, "elettrone")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.eBusy or 0) then
				return
			end
			cloud(ps, item, w)
		end,
	}
end
