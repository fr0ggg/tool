-- RULLO COMPRESSORE (stella H, cavalcatura): carica e schiaccia come sempre. Ogni tanto si pianta sul
-- posto e accende la VIBRAZIONE: il rullo davanti trema all'impazzata ("TRRRRRR!") e attorno si accende
-- un grande cerchio. Dal rullo partono tre ondate nel terreno, una piu' larga dell'altra, mentre sotto si
-- allarga una chiazza di asfalto fresco: l'ultima ondata spiana chi e' dentro, "SPIANATO!", che resta
-- piatto e piccolo per un po'.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YEL = Color3.fromRGB(255, 200, 30)
	local TAR = Color3.fromRGB(35, 35, 40)
	local STEEL = Color3.fromRGB(120, 125, 135)

	local function vibra(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or YEL)
		local sz = math.clamp(item.size or 1, 0.8, 1.5)
		local R = 16 * sz
		S.hold(me, 2.4)
		local P = S.ground(me.pos)
		S.say(model, "VIBRAZIONE... ON!", c, 0.8)
		S.show("meter", model, { tx = "VIBRO", c = c, dur = 0.7 })
		S.warn(P, R, 1.6, c)
		-- il rullo d'acciaio che trema davanti
		local h = S.height(model)
		local drum = S.part({ shape = "Cylinder", size = Vector3.new(h * 0.9, h * 0.55, h * 0.55), color = item.colors[2] or STEEL, mat = "Metal", life = 2.3 })
		local tar = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 2, 2), color = TAR, mat = "Slate", transp = 0.15, life = 2.6 })
		local spread = 2
		S.loop(function(dt, tt)
			if not (drum.Parent and model.Parent and me.alive) then
				return false
			end
			local base = S.cf(model)
			local j = Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 0.35
			drum.CFrame = base * CFrame.new(Vector3.new(0, h * 0.28, -h * 0.55) + j)
			tar.Size = Vector3.new(0.2, spread * 2, spread * 2)
			tar.CFrame = CFrame.new(P + UP * 0.12) * CFrame.Angles(0, 0, math.pi / 2)
			return tt < 2.2 and S.alive(rec)
		end, 2.4)
		S.say(drum, "TRRRRRR!", STEEL, 1.6)
		local seen = {}
		local radii = { 6 * sz, 11 * sz, R }
		for i = 1, 3 do
			S.seq({ { 0.7 + (i - 1) * 0.45, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local r = radii[i]
				spread = r * 0.6
				S.show("ring", P + UP * 0.5, { c = c, r = r, dur = 0.35 })
				S.fx("quake", { pos = P, r = r })
				if i < 3 then
					local _, list = S.hit(me, P, r, 3 * k, { knock = 4, fx = item.fx, skip = seen, bag = rec })
					for j = 1, #(list or {}) do
						seen[list[j].u] = true
					end
					return
				end
				local _, list = S.hit(me, P, r, 7 * k, { knock = 8, stun = 0.6, fx = item.fx, bag = rec })
				S.show("label", P + UP * 6, { tx = "SPIANATO!", c = c, size = 1.1 })
				for j = 1, #(list or {}) do
					local v = list[j].u
					S.status(v, "shrink", 2.5, 0.6, me)
					S.show("bubble", v, { tx = "SONO UN FOGLIO!", c = c })
				end
			end } })
		end
		S.seq({ { 1.95, function()
			if tar.Parent then
				S.say(P + UP * 2, "ASFALTO FRESCO", TAR, 0.7)
				S.show("smoke", P, { c = Color3.fromRGB(90, 90, 95), n = 6 })
				S.fade(tar, 0.6)
			end
		end } })
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 16,
				pause = 2.4,
				next = G.now() + 0.4,
				fn = function(me, t)
					return vibra(me, t, rec)
				end,
			}
		end,
	}
end
