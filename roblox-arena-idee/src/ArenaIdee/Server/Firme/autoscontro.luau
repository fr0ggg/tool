-- AUTOSCONTRO (stella E, cavalcatura): l'auto carica come sempre, con l'asta sul retro che sfrega il
-- soffitto invisibile e fa scintille. Ogni tanto punta il nemico: "BIP BIP!", l'asta sprizza scintille
-- impazzite e un cerchio segna il punto. Poi lo sperona: "BOING!" rimbalzate tutti e due, ma lui vola
-- tre volte piu' lontano dell'auto, che rincula indietro sculettando.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SPARK = Color3.fromRGB(255, 230, 120)

	local function bump(me, t, rec, st)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or SPARK)
		S.hold(me, 1.6)
		local tp = S.ground(G.pos(t))
		local dir = G.flatDir(me.pos, tp)
		local from = me.pos
		local hitAt = tp - dir * 2
		st.crazy = true
		S.say(model, "BIP BIP!", c, 0.7)
		S.warn(tp, 4.5, 0.6, c)
		S.seq({
			{ 0.6, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.fx("dash", { model = model, c = c })
				S.anim(0.22, function(a)
					if me.alive then
						me.pos = from:Lerp(hitAt, a * a)
						me.facing = dir
					end
				end, function()
					if not me.alive then
						return
					end
					S.show("label", tp + UP * 4, { tx = "BOING!", c = c })
					S.show("sparkle", tp + UP * 2, { c = c, n = 14 })
					S.shake(tp, 0.6)
					S.hit(me, tp, 4.5, 9 * k, { knock = 95, up = 30, fx = item.fx, bag = rec })
					-- l'auto rimbalza indietro: un terzo della spinta
					local back = me.pos
					S.anim(0.4, function(a)
						if me.alive then
							me.pos = back:Lerp(S.ground(back - dir * 6), S.ease.out(a))
							me.facing = (dir + Vector3.new(-dir.Z, 0, dir.X) * math.sin(a * 18) * 0.4).Unit
						end
					end)
				end)
			end },
			{ 1.4, function()
				st.crazy = false
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			local model = u.model
			if not model then
				return
			end
			local h = S.height(model)
			local st = { crazy = false }
			local pole = S.part({ shape = "Cylinder", size = Vector3.new(h * 1.6, 0.18, 0.18), color = Color3.fromRGB(150, 150, 160), mat = "Metal" })
			local tip = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = SPARK, neon = true })
			S.loop(function(dt, tt)
				if not (u.alive and model.Parent and S.alive(rec)) then
					S.remove(pole)
					S.remove(tip)
					return false
				end
				local f = u.facing or Vector3.new(0, 0, -1)
				local base = u.pos + UP * (h * 0.6) - f * (h * 0.35)
				local top = base + UP * h * 1.6
				pole.CFrame = CFrame.new((base + top) / 2) * CFrame.Angles(0, 0, math.pi / 2)
				tip.CFrame = CFrame.new(top)
				local fl = st.crazy and 0.35 or 0.12
				tip.Transparency = math.random() < 0.5 and 0 or 0.6
				tip.Size = Vector3.new(1, 1, 1) * (0.5 + math.random() * fl * 4)
				return true
			end, 30)
			u.special = {
				every = 5,
				range = 24,
				pause = 1.6,
				next = G.now() + 0.3,
				fn = function(me, t)
					return bump(me, t, rec, st)
				end,
			}
		end,
	}
end
