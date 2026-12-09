-- RANA ELETTRICA (stella O, summon): le ranocchie-robot giocattolo che saltano sfrigolando restano. Ogni
-- tanto una si accende l'antennina, "RIBBIT? BZZT!", e attorno al nemico spuntano tre NINFEE DI METALLO.
-- La rana ci salta sopra una dopo l'altra, "1/3... 2/3... 3/3", e dietro di lei si stende un filo
-- elettrico acceso da una ninfea all'altra. Quando il triangolo si chiude (il cerchio e' l'avviso):
-- "CIRCUITO CHIUSO!", tre scintille corrono dalle ninfee al nemico in mezzo e lo lasciano tutto frizzante.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local VOLT = Color3.fromRGB(255, 240, 80)
	local TIN = Color3.fromRGB(170, 200, 190)

	local function circuit(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		-- un circuito alla volta per tutte le ranocchie
		if (rec.ranaBusy or 0) > G.now() then
			return false
		end
		rec.ranaBusy = G.now() + 3
		local item = rec.item
		local k = S.mul(item)
		local cG = item.colors[1] or Color3.fromRGB(80, 200, 90)
		local c = G.fxColor(item.fx, VOLT)
		S.hold(me, 2.8)
		local P = S.ground(G.pos(t))
		local A = S.ground(me.pos)
		local L = 2.9
		local pads, wires, spots = {}, {}, {}
		local base = G.flatDir(P, A)
		if base.Magnitude < 0.1 then
			base = Vector3.new(1, 0, 0)
		end
		for i = 1, 3 do
			local an = (i - 1) * math.pi * 2 / 3
			local v = base * math.cos(an) + Vector3.new(-base.Z, 0, base.X) * math.sin(an)
			spots[i] = S.ground(P + v * 5)
			pads[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 2.6, 2.6), color = TIN, mat = "Metal", life = L, cf = CFrame.new(spots[i] + UP * 0.15) * CFrame.Angles(0, 0, math.pi / 2) })
			wires[i] = S.part({ size = Vector3.new(0.2, 0.2, 0.2), color = c, neon = true, transp = 1, life = L })
		end
		local antenna = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = c, neon = true, life = L })
		S.loop(function(dt, tt)
			if not (antenna.Parent and me.alive) then
				S.remove(antenna)
				return false
			end
			antenna.Position = me.pos + UP * ((me.hover or 0) + S.height(model) + 0.5 + math.sin(tt * 20) * 0.1)
			antenna.Transparency = (math.floor(tt * 10) % 2 == 0) and 0 or 0.5
			return true
		end, L)
		S.say(model, "RIBBIT? BZZT!", cG, 0.6)
		local function wire(i, a, b)
			local mid = (a + b) / 2 + UP * 0.35
			wires[i].Size = Vector3.new(0.2, 0.2, (b - a).Magnitude)
			wires[i].CFrame = CFrame.lookAt(mid, b + UP * 0.35)
			wires[i].Transparency = 0
		end
		local h0 = (me.heldBy and me.heldBy.hover) or 0
		for i = 1, 3 do
			G.after(0.15 + (i - 1) * 0.45, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local from = S.ground(me.pos)
				local to = spots[i]
				me.facing = G.flatDir(from, to)
				S.anim(0.35, function(a)
					if me.alive then
						me.pos = S.ground(from:Lerp(to, a))
						me.hover = h0 + 5 * 4 * a * (1 - a)
					end
				end, function()
					me.hover = h0
					pads[i].Color = c
					pads[i].Material = Enum.Material.Neon
					S.show("label", to + UP * 4, { tx = i .. "/3", c = c, size = 0.8 })
					S.show("sparkle", to + UP, { c = c, n = 5 })
					if i > 1 then
						wire(i - 1, spots[i - 1], to)
					end
				end)
			end, "rana salto")
		end
		S.seq({
			{ 1.2, function()
				if S.alive(rec) then
					S.warn(P, 4.5, 0.8, c)
				end
			end },
			{ 1.6, function()
				if me.alive then
					wire(3, spots[3], spots[1])
					S.say(model, "QUASI...", cG, 0.4)
				end
			end },
			{ 2.05, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				for i = 1, 3 do
					S.fx("bolt", { c = c, from = spots[i] + UP * 0.5, to = P + UP * 2 })
				end
				S.show("label", P + UP * 6, { tx = "CIRCUITO CHIUSO!", c = c, size = 1.2 })
				S.show("flash", P, { c = c, r = 10 })
				S.hit(me, P, 4.5, 9 * k, { knock = 10, stun = 0.7, fx = item.fx, bag = rec })
			end },
			{ 2.5, function()
				if me.alive then
					S.say(model, "RIBBIT!", cG, 0.4)
				end
				for i = 1, 3 do
					S.fade(pads[i], 0.3)
					S.fade(wires[i], 0.3)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			if not u.model then
				return
			end
			u.special = {
				every = 7,
				range = 24,
				pause = 2.6,
				next = G.now() + 0.5,
				fn = function(me, t)
					return circuit(me, t, rec)
				end,
			}
		end,
	}
end
