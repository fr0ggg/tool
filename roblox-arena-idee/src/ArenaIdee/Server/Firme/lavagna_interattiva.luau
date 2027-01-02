-- LAVAGNA INTERATTIVA (stella M, beam): il raggio che abbaglia resta. Al primo colpo e poi ogni quattro la
-- lavagna digitale "seleziona" il nemico: attorno a lui compare il riquadro tratteggiato coi quattro
-- quadratini agli angoli, "SELEZIONATO". Poi i quadratini si stringono, "RIDIMENSIONA!", e lui si rimpicciolisce.
-- Infine dal cielo arriva il CESTINO col coperchio che sbatte: "TRASCINA NEL CESTINO!"... "ELIMINATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(60, 150, 255)
	local WHITE = Color3.fromRGB(245, 245, 250)
	local BIN = Color3.fromRGB(120, 130, 145)

	local function selectE(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 55)
		if not e then
			return
		end
		local k = S.mul(item)
		local cW = item.colors[1] or WHITE
		local c = G.fxColor(item.fx, BLUE)
		local P = S.ground(G.pos(e))
		local L = 3.1
		local st = { half = 4.5, binY = 18, lid = 0, binOn = false }
		local bars, knobs = {}, {}
		for i = 1, 4 do
			bars[i] = S.part({ size = Vector3.new(0.25, 0.25, 9), color = c, neon = true, transp = 0.2, life = L })
			knobs[i] = S.part({ size = Vector3.new(0.9, 0.9, 0.9), color = cW, life = L })
		end
		local bin = S.part({ shape = "Cylinder", size = Vector3.new(4, 3.4, 3.4), color = item.colors[2] or BIN, mat = "Metal", transp = 1, life = L })
		local lid = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 3.7, 3.7), color = cW, mat = "Metal", transp = 1, life = L })
		S.loop(function(dt, t)
			if not bin.Parent then
				return false
			end
			local h = st.half
			local corners = { Vector3.new(-h, 0, -h), Vector3.new(h, 0, -h), Vector3.new(h, 0, h), Vector3.new(-h, 0, h) }
			for i = 1, 4 do
				local a = P + corners[i] + UP * (1.2 + 0.2 * math.sin(t * 8 + i))
				local b = P + corners[i % 4 + 1] + UP * 1.2
				bars[i].Size = Vector3.new(0.25, 0.25, math.max(0.5, (b - a).Magnitude))
				bars[i].CFrame = CFrame.lookAt((a + b) / 2, b)
				knobs[i].CFrame = CFrame.new(a) * CFrame.Angles(0, t * 3, 0)
			end
			local top = P + UP * (st.binY + 2)
			bin.CFrame = CFrame.new(top) * CFrame.Angles(0, 0, math.pi / 2)
			lid.CFrame = CFrame.new(top + UP * 2.1 + Vector3.new(1.8, 0, 0)) * CFrame.Angles(0, 0, st.lid) * CFrame.new(-1.8, 0, 0) * CFrame.Angles(0, 0, math.pi / 2)
			return true
		end, L)
		S.say(u.model, "SELEZIONA!", c, 0.7)
		S.show("label", P + UP * 6, { tx = "SELEZIONATO", c = c, size = 0.9 })
		S.warn(P, 4.5, 0.8, c)
		S.seq({
			{ 0.8, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "RIDIMENSIONA!", c = cW, size = 1 })
				S.anim(0.3, function(a)
					st.half = 4.5 - 3 * S.ease.out(a)
				end, function()
					if not u.alive then
						return
					end
					local _, list = S.hit(u, P, 4.5, 4 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = w })
					for i = 1, #list do
						S.status(list[i].u, "shrink", 2.2)
					end
					S.show("ring", P + UP, { c = c, r = 4 })
				end)
			end },
			{ 1.3, function()
				if not u.alive then
					return
				end
				bin.Transparency = 0
				lid.Transparency = 0
				S.say(P + UP * 9, "TRASCINA NEL CESTINO!", cW, 0.9)
				S.warn(P, 3.8, 0.75, c)
				S.anim(0.3, function(a)
					st.lid = math.sin(a * math.pi * 2) * 0.9
				end)
			end },
			{ 2.0, function()
				S.anim(0.2, function(a)
					st.binY = 18 * (1 - a * a)
				end, function()
					if not u.alive then
						return
					end
					S.hit(u, P, 3.8, 8 * k, { knock = 12, stun = 1, fx = item.fx, bag = w })
					S.fx("thud", { pos = P, r = 3 })
					S.show("label", P + UP * 7, { tx = "ELIMINATO!", c = c, size = 1.3 })
					S.show("props", P + UP * 2, { c = cW, n = 8, mode = "cube" })
					S.anim(0.4, function(a)
						st.lid = -math.sin(a * math.pi) * 1.2
					end)
				end)
			end },
			{ 2.7, function()
				for i = 1, 4 do
					S.fade(bars[i], 0.3)
					S.fade(knobs[i], 0.3)
				end
				S.fade(bin, 0.3)
				S.fade(lid, 0.3)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.lavBusy or 0) then
				return
			end
			w.lavBusy = G.now() + 2.9
			selectE(ps, item, w)
		end,
	}
end
