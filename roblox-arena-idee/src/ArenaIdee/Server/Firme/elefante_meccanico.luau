-- ELEFANTE MECCANICO (stella R, mount): l'elefante a vapore con tre posti in groppa e la proboscide che spara
-- acqua resta. Ogni tanto pero' fischia come una vecchia caldaia, "PRRR-TUUT!", sbuffa vapore dalla schiena e
-- punta la proboscide sotto il nemico (il cerchio e' l'avviso): parte un GETTO D'ACQUA dritto in su che lo
-- solleva e lo fa ballonzolare in cima come la pallina di un tirassegno, "HOP! HOP!". Poi l'elefante fischia
-- ancora, "TUUUT!", chiude il rubinetto... e lui ricade nella pozza: "PLOF!", con un'onda che spinge via tutti.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(90, 170, 255)
	local STEAM = Color3.fromRGB(240, 240, 240)
	local BRASS = Color3.fromRGB(200, 150, 70)

	local function fountain(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cB = item.colors[1] or BRASS
		local c = G.fxColor(item.fx, WATER)
		S.hold(me, 3.2)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		me.facing = d
		local h = S.height(model)
		S.say(model, "PRRR-TUUT!", cB, 0.7)
		S.show("smoke", me.pos + UP * (h + 1), { c = STEAM, n = 5 })
		S.warn(P, 3.5, 1.0, c)
		local beam = S.part({ size = Vector3.new(0.8, 0.8, 1), color = c, transp = 0.35, mat = "Glass", life = 2.6 })
		local col = S.part({ shape = "Cylinder", size = Vector3.new(1, 2.6, 2.6), color = c, transp = 0.3, mat = "Glass", life = 2.6 })
		beam.Transparency = 1
		col.Transparency = 1
		local st = { on = false, top = 0, bob = 0 }
		S.loop(function(dt, tt)
			if not (beam.Parent and S.alive(rec) and model.Parent) then
				return false
			end
			if st.on then
				st.bob = st.bob + (dt or 0.03) * 9
				local tip = me.pos + d * (h * 0.75) + UP * (h * 0.55)
				local foot = P + UP * 0.3
				beam.Transparency = 0.35
				beam.Size = Vector3.new(0.8, 0.8, math.max((foot - tip).Magnitude, 0.5))
				beam.CFrame = CFrame.lookAt(tip:Lerp(foot, 0.5), foot)
				local hh = math.max(st.top + math.sin(st.bob) * 1.2, 0.5)
				col.Transparency = 0.3
				col.Size = Vector3.new(hh, 2.6, 2.6)
				col.CFrame = CFrame.new(P + UP * (hh / 2)) * CFrame.Angles(0, 0, math.pi / 2)
			else
				beam.Transparency = 1
				col.Transparency = 1
			end
			return tt < 2.6
		end, 2.6)
		S.seq({
			{ 1.0, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				st.on = true
				S.anim(0.3, function(a)
					st.top = 7 * S.ease.back(a)
				end)
				S.show("label", P + UP * 9, { tx = "HOP! HOP!", c = c, size = 1.1 })
				local n = S.hit(me, P, 3.5, 4 * k, { knock = 0, fx = item.fx, bag = rec })
				if n > 0 then
					S.status(t, "lift", 1.4, 1, me)
				end
			end },
			{ 1.45, function()
				if st.on and S.alive(rec) then
					S.hit(me, P, 3.5, 2 * k, { knock = 0, fx = item.fx, bag = rec })
					S.show("props", P + UP * 7, { mode = "ball", c = c, n = 5, size = 0.3 })
				end
			end },
			{ 1.75, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.warn(P, 5, 0.65, c)
				S.say(model, "TUUUT!", cB, 0.6)
				S.show("smoke", me.pos + UP * (h + 1), { c = STEAM, n = 5 })
			end },
			{ 2.1, function()
				st.on = false
			end },
			{ 2.4, function()
				if not S.alive(rec) then
					return
				end
				S.show("label", P + UP * 6, { tx = "PLOF!", c = c, size = 1.3 })
				S.show("ring", P + UP * 0.4, { c = c, r = 6, n = 2 })
				S.hit(me, P, 5, 9 * k, { knock = 15, up = 4, fx = item.fx, bag = rec })
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			if not u.model then
				return
			end
			u.special = { every = 7, range = 30, pause = 3.2, next = G.now() + 0.4, fn = function(me, t)
				return fountain(me, t, rec)
			end }
		end,
	}
end
