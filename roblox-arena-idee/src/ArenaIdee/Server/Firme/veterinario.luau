-- VETERINARIO (stella G, evocazione): il gatto del veterinario fa le fusa e ti cura come sempre. Ogni
-- tanto gli mettono il COLLARE A CONO delle visite: il cono si allarga attorno alla testa, il gatto lo
-- punta sul nemico come un megafono (davanti si accende il ventaglio d'avviso) e... "MIAAAAAO!": l'urlo
-- amplificato spinge via chi c'e'. Poi si calma, si toglie il cono e fa le fusa: "PRRR...", e ti cura un po'.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local COLLAR = Color3.fromRGB(235, 240, 245)
	local SOUND = Color3.fromRGB(255, 200, 90)

	local function megaphone(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, SOUND)
		local h = math.clamp(me.height or 2.5, 1.5, 5)
		S.hold(me, 2.7)
		local d = G.flatDir(me.pos, G.pos(t))
		me.facing = d
		-- il cono: quattro anelli sempre piu' larghi davanti alla testa
		local rings = {}
		for i = 1, 4 do
			rings[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1, 1), color = COLLAR, mat = "Glass", transp = 0.25, life = 2.6 })
		end
		local open, buzz = 0, 0
		S.loop(function(dt, tt)
			if not (me.alive and rings[1].Parent) or tt > 2.4 then
				for i = 1, 4 do
					S.remove(rings[i])
				end
				return false
			end
			local head = me.pos + UP * (h * 0.75) + d * (h * 0.45)
			local jit = Vector3.new(math.sin(tt * 70), math.cos(tt * 60), 0) * 0.12 * buzz
			for i = 1, 4 do
				local dia = (1.2 + i * 0.9) * open + 0.05
				rings[i].Size = Vector3.new(0.15, dia, dia)
				local p = head + d * (i * 0.35 * open) + jit
				rings[i].CFrame = CFrame.lookAt(p, p + d) * CFrame.Angles(0, math.pi / 2, 0)
			end
			return true
		end, 2.6)
		S.say(model, "VISITA!", COLLAR, 0.6)
		S.anim(0.4, function(a)
			open = S.ease.back(a)
		end)
		S.seq({
			{ 0.4, function()
				if not me.alive then
					return
				end
				S.say(model, "mmmh...", c, 0.6)
				for i = 1, 3 do
					S.warn(S.ground(me.pos + d * (i * 5)), 2.5 + i * 1.5, 0.7, c)
				end
			end },
			{ 1.1, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				buzz = 1
				S.say(model, "MIAAAAAO!", c, 0.9)
				local mouth = me.pos + UP * (h * 0.75) + d * (h * 0.45 + 1.5)
				S.fx("cone", { c = c, dir = d, from = mouth, range = 18 })
				S.show("ring", mouth + d * 4, { c = c, r = 5, dur = 0.5 })
				S.show("shake", me.pos, { r = 22, size = 0.6 })
				S.cone(me, me.pos, d, 18, 55, 7 * k, { knock = 45, up = 8, stun = 0.4, fx = item.fx, bag = rec })
			end },
			{ 1.7, function()
				buzz = 0
				S.anim(0.4, function(a)
					open = 1 - a
				end)
			end },
			{ 2.1, function()
				if not me.alive then
					return
				end
				S.say(model, "PRRR...", COLLAR, 0.9)
				local o = S.owner(rec)
				if o and o.alive and (G.pos(o) - me.pos).Magnitude < 40 then
					G.heal(o, 8, o)
					S.fx("heal", { amt = 8, pos = G.pos(o) })
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 7, range = 20, pause = 2.7, fn = function(me, t)
				return megaphone(me, t, rec)
			end }
		end,
	}
end
