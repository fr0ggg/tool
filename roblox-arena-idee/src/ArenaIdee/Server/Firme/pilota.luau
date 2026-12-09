-- PILOTA (stella G, cavalcatura): il biplano passa radente come sempre. Ogni tanto il pilota grida
-- "VIRATA!" e gira tutto attorno al nemico lasciando una corona di sbuffi di fumo bianco (il cerchio
-- d'avviso per terra). Chiuso il giro: "STRINGI!", tutti gli sbuffi corrono verso il centro e si
-- scontrano in un nuvolone: chi c'e' dentro vola in alto e resta stordito, con la testa che gira.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SMOKE = Color3.fromRGB(245, 245, 245)
	local N = 10

	local function lasso(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or Color3.fromRGB(220, 40, 40))
		local cs = G.fxColor(item.fx, SMOKE)
		S.hold(me, 2.6)
		local P = S.ground(G.pos(t))
		local R = 9 * math.clamp(item.size or 1, 0.8, 1.3)
		local off = me.pos - P
		local a0 = math.atan2(off.Z, off.X)
		S.say(model, "VIRATA!", c, 0.7)
		S.warn(P, R, 1.75, c)
		local puffs, dropped = {}, 0
		local start = me.pos
		-- il giro attorno al nemico, con gli sbuffi
		S.anim(1.3, function(a)
			if not me.alive then
				return
			end
			local ang = a0 + a * math.pi * 2
			local ring = P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * R
			if a < 0.12 then
				me.pos = start:Lerp(ring, a / 0.12)
			else
				me.pos = ring
			end
			me.facing = Vector3.new(-math.sin(ang), 0, math.cos(ang))
			local want = math.floor(a * N)
			while dropped < want and dropped < N do
				dropped = dropped + 1
				puffs[dropped] = S.part({ shape = "Ball", size = Vector3.new(2.6, 2.6, 2.6), cf = CFrame.new(G.pos(me) - me.facing * 2), color = cs, transp = 0.25, life = 2.6 })
			end
		end, function()
			if not (me.alive and S.alive(rec) and model.Parent) then
				for i = 1, #puffs do
					S.remove(puffs[i])
				end
				return
			end
			S.say(model, "STRINGI!", c, 0.7)
			local mid = P + UP * 3
			for i = 1, #puffs do
				local p = puffs[i]
				if p.Parent then
					S.fly(p, p.Position, mid, 0.4, 0)
				end
			end
			G.after(0.42, function()
				for i = 1, #puffs do
					S.remove(puffs[i])
				end
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.fx("cloud", { c = cs, pos = mid, r = 5, time = 1 })
				S.show("smoke", mid, { c = cs, n = 10, r = 5 })
				S.show("label", mid + UP * 4, { tx = "PUFF!", c = c, size = 1.3 })
				local n, list = S.hit(me, P, 5, 12 * k, { knock = 20, up = 35, fx = item.fx, bag = rec })
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1.5, 1, me)
				end
			end, "pilota nuvolone")
		end)
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 9, range = 40, pause = 2.6, fn = function(me, t)
				return lasso(me, t, rec)
			end }
		end,
	}
end
