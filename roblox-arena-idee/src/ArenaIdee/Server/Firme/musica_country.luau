-- MUSICA COUNTRY (stella P, throw): il lazo lanciato a ritmo che tira a te il nemico resta. In piu' arriva
-- l'ARMONICA A BOCCA gigante, che suona come un treno: entra di lato e sbuffa piano, "CIUF... CIUF...",
-- mentre per terra si accende il binario che passa sotto il nemico (e' l'avviso). Poi fischia
-- "TU-TUUU!", parte a tutta velocita' lungo il binario e lo travolge come una locomotiva, e in fondo si
-- ferma con l'ultimo accordo: "UIII-HAAA!"... "DLEN!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CHROME = Color3.fromRGB(205, 210, 220)
	local WOOD = Color3.fromRGB(150, 95, 50)
	local DARK = Color3.fromRGB(30, 25, 25)
	local STEAM = Color3.fromRGB(245, 245, 245)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.6
			rec.expires = G.now() + 3.6
			if not (u and u.alive) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cW = item.colors[2] or WOOD
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 190, 70))
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = Vector3.new(0, 0, -1)
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local A = P + side * 15
				local B = P - side * 15
				local L = 3.2
				local core = S.part({ size = Vector3.new(7, 1.4, 1.6), color = cW, mat = "Wood", life = L })
				local plateT = S.part({ size = Vector3.new(7.4, 0.5, 1.9), color = CHROME, mat = "Metal", life = L })
				local plateB = S.part({ size = Vector3.new(7.4, 0.5, 1.9), color = CHROME, mat = "Metal", life = L })
				local holes = {}
				for i = 1, 5 do
					holes[i] = S.part({ size = Vector3.new(0.7, 0.6, 0.2), color = DARK, life = L })
				end
				-- st.pos = centro dell'armonica, st.bob = sobbalzo del treno
				local st = { pos = A + UP * 2, bob = 0.15 }
				S.loop(function(dt, t)
					if not core.Parent then
						return false
					end
					local cf = CFrame.lookAt(st.pos, st.pos - side) * CFrame.Angles(0, math.pi / 2, 0)
					cf = cf * CFrame.new(0, math.abs(math.sin(t * 12)) * st.bob, 0)
					core.CFrame = cf
					plateT.CFrame = cf * CFrame.new(0, 0.9, 0)
					plateB.CFrame = cf * CFrame.new(0, -0.9, 0)
					for i = 1, 5 do
						holes[i].CFrame = cf * CFrame.new((i - 3) * 1.3, 0, -0.85)
					end
					return true
				end, L)
				-- il binario acceso e' l'avviso
				local mid = S.ground(P) + UP * 0.08
				S.part({ size = Vector3.new(3.2, 0.1, 30), color = c, neon = true, transp = 0.6, life = 1.4, cf = CFrame.lookAt(mid, mid + side) })
				S.warn(P, 3.5, 1.3, c)
				S.say(core, "CIUF... CIUF...", STEAM, 0.9)
				local slow = A + UP * 2 - side * 4
				S.anim(0.9, function(a)
					st.pos = (A + UP * 2):Lerp(slow, a)
				end)
				for i = 1, 3 do
					G.after((i - 1) * 0.35, function()
						S.show("smoke", st.pos + UP * 1.5, { c = STEAM, n = 3 })
					end, "armonica sbuffo")
				end
				G.after(1.0, function()
					S.show("label", st.pos + UP * 3.5, { tx = "TU-TUUU!", c = c, size = 1.2 })
					st.bob = 0.35
				end, "armonica fischio")
				G.after(1.3, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local seen = {}
					local prev = st.pos
					local from = st.pos
					S.anim(0.55, function(a)
						st.pos = from:Lerp(B + UP * 2, a)
						S.sweep(u, prev, st.pos, 2.6, 10 * k, { knock = 22, up = 9, fx = item.fx, bag = rec }, seen)
						prev = st.pos
					end, function()
						st.bob = 0
						S.say(core, "UIII-HAAA!", cW, 0.6)
						S.show("label", st.pos + UP * 4, { tx = "DLEN!", c = CHROME, size = 1 })
						S.show("glyphs", st.pos + UP * 2, { tx = "♪", c = c, n = 6, mode = "burst" })
					end)
				end, "armonica corsa")
				G.after(2.6, function()
					S.fade(core, 0.4)
					S.fade(plateT, 0.4)
					S.fade(plateB, 0.4)
					for i = 1, 5 do
						S.fade(holes[i], 0.4)
					end
				end, "armonica via")
			end, "musica country")
		end,
	}
end
