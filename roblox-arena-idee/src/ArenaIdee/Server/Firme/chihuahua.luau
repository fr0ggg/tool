-- CHIHUAHUA (stella H, summon): il cagnetto morde e abbaia come sempre, ma ogni tanto SI CREDE ENORME:
-- trema di rabbia e a ogni abbaio diventa piu' grande ("yip!" "YAP!" "WAAAF!!!"), rosso e fumante,
-- mentre sotto il nemico si accende il cerchio. Poi gli piomba addosso gigante: "CHOMP!" e lo fa volare.
-- Subito dopo si sgonfia come un palloncino ("pfff... yip.") e torna tascabile, tutto soddisfatto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(255, 70, 60)
	local CREAM = Color3.fromRGB(250, 225, 180)
	local BARKS = { "yip!", "YAP!", "WAAAF!!!" }

	local function tantrum(me, t, rec)
		local model = me.model
		if me.huge or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, RED)
		local okS, sc0 = pcall(function()
			return model:GetScale()
		end)
		local sc = (okS and type(sc0) == "number") and math.max(0.3, sc0) or 1
		me.huge = true
		S.hold(me, 2.9)
		me.facing = G.flatDir(me.pos, G.pos(t))
		local P
		-- tre abbai, sempre piu' grande
		for i = 1, 3 do
			G.after((i - 1) * 0.5, function()
				if not (me.alive and model.Parent) then
					return
				end
				S.grow(model, sc * (1 + (i - 1) * 0.6), sc * (1 + i * 0.6), 0.3)
				S.say(model, BARKS[i], i == 3 and RED or CREAM, 0.5)
				S.show("ring", G.pos(me), { c = c, r = 3 + i * 3, dur = 0.35 })
				S.pose(model, "Tail", CFrame.Angles(math.rad(-50 + i * 20), 0, 0), 0.15)
				if i == 2 then
					S.show("tint", model, { c = RED, dur = 1.5 })
					S.show("smoke", G.pos(me) + UP * 2, { c = Color3.fromRGB(240, 240, 240), n = 4 })
					if t.alive then
						P = S.ground(G.pos(t))
						S.warn(P, 4, 1.25, c)
						me.facing = G.flatDir(me.pos, P)
					end
				elseif i == 3 then
					S.shake(G.pos(me), 1)
				end
			end, "chihuahua abbaio")
		end
		-- il balzo da gigante
		G.after(1.4, function()
			if not (me.alive and model.Parent and P and S.alive(rec)) then
				return
			end
			local from = me.pos
			local to = P - G.flatDir(from, P) * 1.5
			S.anim(0.35, function(a)
				if me.alive then
					me.pos = S.ground(from:Lerp(to, a))
				end
			end, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 6, { tx = "CHOMP!", c = RED, size = 1.4 })
				S.fx("bite", { model = model, pos = P + UP * 2 })
				S.fx("thud", { pos = P, r = 4 })
				S.hit(me, P, 4, 8 * k, { knock = 40, up = 20, fx = item.fx, bag = rec })
			end)
		end, "chihuahua balzo")
		-- si sgonfia
		G.after(2.2, function()
			if model.Parent then
				S.grow(model, sc * 2.8, sc, 0.4)
				S.say(model, "pfff... yip.", CREAM, 0.8)
				S.pose(model, "Tail", CFrame.new(), 0.2)
			end
			me.huge = nil
		end, "chihuahua sgonfio")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 35,
				pause = 2.4,
				next = G.now() + 0.5,
				fn = function(me, t)
					return tantrum(me, t, rec)
				end,
			}
		end,
	}
end
