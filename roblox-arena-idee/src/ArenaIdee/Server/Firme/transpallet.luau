-- TRANSPALLET (stella I, mount): ci sali sopra e carichi via la gente come sempre. Ogni tanto pero' si
-- ferma e fa una SPEDIZIONE: un rotolo di pellicola trasparente gira attorno al nemico salendo e lo
-- avvolge strato dopo strato ("IMBALLO!"), lasciandolo impacchettato e fermo. Poi il transpallet fa
-- "BIP... BIP..." in retromarcia, prende la rincorsa e lo spedisce lontano a tutta forza: "SPEDITO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FILM = Color3.fromRGB(215, 235, 245)
	local NB = 4

	local function ship(me, t, rec)
		local model = me.model
		if me.shipping or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local cY = item.colors[1] or Color3.fromRGB(240, 200, 40)
		local c = G.fxColor(item.fx, cY)
		me.shipping = true
		S.hold(me, 2.8)
		local O = S.ground(me.pos)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		me.facing = d
		local R = 3 * sz
		local spool = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 1, 1), color = FILM, mat = "Glass", transp = 0.2, life = 3 })
		local bands = {}
		for i = 1, NB do
			bands[i] = S.part({ shape = "Cylinder", size = Vector3.new(1.2, R * 2, R * 2), cf = CFrame.new(P + UP * (0.8 + (i - 1) * 1.4)) * CFrame.Angles(0, 0, math.pi / 2), color = FILM, mat = "Glass", transp = 1, life = 3 })
		end
		S.say(model, "IMBALLO!", cY, 0.8)
		S.warn(P, R, 1, c)
		S.anim(0.95, function(a)
			if not spool.Parent then
				return
			end
			local ang = a * math.pi * 6
			local h = 0.8 + a * (NB - 1) * 1.4
			spool.CFrame = CFrame.new(P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * (R + 0.4) + UP * h) * CFrame.Angles(0, 0, math.pi / 2)
			local n = math.floor(a * NB) + 1
			for i = 1, math.min(n, NB) do
				bands[i].Transparency = 0.55
			end
		end, function()
			S.fade(spool, 0.2)
			if not (me.alive and S.alive(rec)) then
				return
			end
			S.show("label", P + UP * 8, { tx = "IMBALLATO!", c = FILM, size = 1.1 })
			S.hit(me, P, R + 0.3, 3 * k, { knock = 0, stun = 1.2, fx = item.fx, bag = rec })
		end)
		-- retromarcia e rincorsa
		G.after(1.05, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			S.say(model, "BIP... BIP...", Color3.fromRGB(255, 150, 40), 0.6)
			S.warn(P, R + 0.5, 0.75, c)
			local o0 = me.pos
			S.anim(0.5, function(a)
				if me.alive then
					me.pos = S.ground(o0 - d * 3 * S.ease.out(a))
					me.facing = d
				end
			end)
		end, "transpallet retro")
		G.after(1.8, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			local a0 = me.pos
			local a1 = S.ground(P + d * 2)
			local seen, prev = {}, a0
			S.show("label", a0 + UP * 6, { tx = "SPEDITO!", c = cY, size = 1.2 })
			S.anim(0.35, function(a)
				if not me.alive then
					return
				end
				local cur = a0:Lerp(a1, a)
				me.pos = cur
				me.facing = d
				S.sweep(me, prev + UP * 2, cur + UP * 2, 2.6 * sz, 9 * k, { knock = 50, up = 12, fx = item.fx, bag = rec }, seen)
				prev = cur
			end, function()
				S.fx("dash", { c = cY, model = model })
				for i = 1, NB do
					local b = bands[i]
					if b.Parent then
						S.fly(b, b.Position, b.Position + d * 14 + UP * 3, 0.5, 3)
						S.fade(b, 0.5)
					end
				end
			end)
		end, "transpallet carica")
		G.after(2.9, function()
			me.shipping = nil
		end, "transpallet fine")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 30,
				pause = 2.8,
				next = G.now() + 0.6,
				fn = function(me, t)
					return ship(me, t, rec)
				end,
			}
		end,
	}
end
