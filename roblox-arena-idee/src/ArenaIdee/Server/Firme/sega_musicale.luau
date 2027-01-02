-- SEGA MUSICALE (stella P, melee): i colpi che cantano "uuuiiiooo" e confondono restano. Al primo colpo e
-- poi ogni quattro, accanto al nemico si pianta in piedi una SEGA gigante e arriva un ARCHETTO da violino
-- che la suona sul dorso liscio (la sega non taglia nessuno!): "UUUIIIOOO...". Una mano invisibile piega la
-- lama all'indietro e la nota sale sempre piu' acuta (il cerchio e' l'avviso). Poi la lascia andare:
-- "TWOOOING!", la lama scatta di piatto sul nemico come un righello sul banco e vibra a lungo: lui resta confuso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(205, 210, 220)
	local WOOD = Color3.fromRGB(150, 95, 50)
	local HAIR = Color3.fromRGB(245, 240, 220)

	local function play(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.segaT = G.now() + 3.6
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or STEEL
		local cW = item.colors[2] or WOOD
		local c = G.fxColor(item.fx, Color3.fromRGB(190, 120, 255))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		-- la sega si pianta di lato al nemico; il piatto della lama guarda verso di lui
		local B = P - side * 5
		local L = 3.4
		local blade = S.part({ size = Vector3.new(0.15, 9, 2.2), color = cS, mat = "Metal", life = L })
		local teeth = S.part({ size = Vector3.new(0.12, 8.6, 0.3), color = Color3.fromRGB(140, 145, 155), mat = "Metal", life = L })
		local grip = S.part({ size = Vector3.new(0.7, 1.6, 2.8), color = cW, mat = "Wood", life = L })
		local stick = S.part({ shape = "Cylinder", size = Vector3.new(6.4, 0.25, 0.25), color = cW, mat = "Wood", life = L })
		local hair = S.part({ size = Vector3.new(0.08, 0.25, 5.8), color = HAIR, mat = "Fabric", life = L })
		local st = { ang = 0, bow = 0, bowOn = true }
		S.loop(function(dt, t)
			if not blade.Parent then
				return false
			end
			local F = CFrame.lookAt(B, B + d) * CFrame.Angles(0, 0, st.ang)
			blade.CFrame = F * CFrame.new(0, 5.2, 0)
			teeth.CFrame = F * CFrame.new(0, 5.2, 1.2)
			grip.CFrame = F * CFrame.new(0, 0.6, 0)
			if st.bowOn then
				-- l'archetto striscia avanti e indietro sul dorso liscio (lato opposto ai dentini)
				st.bow = math.sin(t * 9) * 2
				local edge = (F * CFrame.new(0, 6.5, -1.15)).Position
				local mid = edge + side * st.bow
				local bc = CFrame.lookAt(mid, mid + side)
				stick.CFrame = bc * CFrame.new(0, 0.45, 0) * CFrame.Angles(0, math.pi / 2, 0)
				hair.CFrame = bc
			end
			return u.alive
		end, L)
		S.fx("spawn", { c = cS, pos = B, r = 2 })
		S.say(blade, "UUUIIIOOO...", c, 1)
		S.show("glyphs", B + UP * 9, { tx = "~", c = c, mode = "rise", n = 5 })
		S.show("meter", B + UP * 11, { tx = "ACUTO", c = c, dur = 1.2 })
		S.anim(1.25, function(a)
			st.ang = 0.75 * S.ease.inOut(a)
		end)
		G.after(0.5, function()
			S.warn(P, 4.5, 0.85, c)
		end, "sega avviso")
		G.after(1.35, function()
			if not u.alive then
				return
			end
			st.bowOn = false
			S.fade(stick, 0.2)
			S.fade(hair, 0.2)
			S.anim(0.12, function(a)
				st.ang = 0.75 - 1.85 * a
			end, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "TWOOOING!", c = c, size = 1.3 })
				S.show("ring", P + UP * 3, { c = c, n = 3 })
				local _, list = S.hit(u, P, 4.5, 7 * k, { knock = 32, up = 6, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1.5)
				end
				-- la lama vibra come un righello e torna dritta
				S.anim(1.3, function(a)
					st.ang = -1.1 * (1 - a) ^ 1.5 * math.cos(a * 34)
				end)
				S.show("glyphs", P + UP * 5, { tx = "?~", c = c, mode = "spin", n = 4 })
			end)
		end, "sega rilascio")
		G.after(3, function()
			S.fade(blade, 0.3)
			S.fade(teeth, 0.3)
			S.fade(grip, 0.3)
		end, "sega via")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.segaT or 0) then
				return
			end
			play(ps, item, w)
		end,
	}
end
