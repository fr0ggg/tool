-- CABRIOLET (stella J, cavalcatura): la decappottabile carica e fa volare tutti come sempre. Ogni tanto
-- pero' decide di PARCHEGGIARE: si gira e fa retromarcia verso il nemico, con i sensori che suonano sempre
-- piu' in fretta, "BIP... BIP.. BIP. BIIIIII!" (il cerchio e' l'avviso). TOC!, il paraurti lo tampona:
-- "OH... SCUSA!". Poi la capote si ripiega, "CAPELLI AL VENTO!", e una folata parte dal sedile: "VUUUSH!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WIND = Color3.fromRGB(200, 240, 255)
	local BEEPS = { { 0.3, "BIP...", Color3.fromRGB(90, 220, 90) }, { 0.75, "BIP..", Color3.fromRGB(180, 220, 60) },
		{ 1.1, "BIP.", Color3.fromRGB(255, 200, 40) }, { 1.35, "BIP!", Color3.fromRGB(255, 140, 40) }, { 1.55, "BIIIIII!", Color3.fromRGB(240, 50, 40) } }

	local function park(me, t, rec)
		local model = me.model
		if me.parking or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, WIND)
		local h = math.clamp(S.height(model), 2, 8)
		me.parking = true
		me.dash = nil
		S.hold(me, 3.2)
		local P = S.ground(G.pos(t))
		local A0 = me.pos
		local d = G.flatDir(A0, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		-- si ferma col paraurti posteriore a ridosso del nemico
		local gap = Vector3.new(P.X - A0.X, 0, P.Z - A0.Z).Magnitude
		local stop = 2.5 + h * 0.6
		local A1 = S.ground(A0 + d * math.max(0, gap - stop))
		S.say(model, "PARCHEGGIO!", c, 0.7)
		S.warn(P, 3.5, 1.75, BEEPS[5][3])
		S.anim(0.3, function(a)
			if me.alive then
				me.facing = d * math.cos(a * math.pi) + Vector3.new(-d.Z, 0, d.X) * math.sin(a * math.pi)
			end
		end)
		G.after(0.3, function()
			S.anim(1.45, function(a)
				if me.alive then
					me.pos = S.ground(A0:Lerp(A1, a * a * (3 - 2 * a)))
					me.facing = -d
				end
			end)
		end, "cabriolet")
		for i = 1, #BEEPS do
			local b = BEEPS[i]
			G.after(b[1], function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local rear = me.pos + d * (h * 0.6) + UP * 1
				S.show("label", rear + UP * 2, { tx = b[2], c = b[3], size = (i == #BEEPS) and 1.2 or 0.8 })
				S.show("ring", rear, { c = b[3], r = 1 + i * 0.4, dur = 0.3 })
			end, "cabriolet bip")
		end
		local top
		S.seq({
			{ 1.8, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 5, { tx = "TOC!", c = BEEPS[5][3], size = 1.2 })
				S.shake(P, 0.4)
				S.hit(me, P, 3.5, 5 * k, { knock = 12, stun = 0.5, fx = item.fx, bag = rec })
				local p0 = me.pos
				S.anim(0.2, function(a)
					if me.alive then
						me.pos = S.ground(p0 - d * math.sin(a * math.pi) * 0.8)
					end
				end)
			end },
			{ 2.0, function()
				if not (me.alive and S.alive(rec) and model.Parent) then
					return
				end
				S.say(model, "OH... SCUSA!", c, 0.5)
				top = S.lid(model, { size = Vector3.new(h * 1.1, 0.25, h * 0.9), pos = Vector3.new(0, h * 0.95, h * 0.1),
					hinge = Vector3.new(0, 0, h * 0.45), color = item.colors[3] or Color3.fromRGB(120, 80, 50) })
				top:open(0.35, -150)
				S.fx("cone", { c = c, dir = d, from = me.pos + UP * 1.5, range = 16 })
				S.warn(S.ground(me.pos + d * 9), 4.5, 0.65, c)
			end },
			{ 2.4, function()
				if model.Parent then
					S.say(model, "CAPELLI AL VENTO!", c, 0.6)
				end
			end },
			{ 2.65, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", S.ground(me.pos + d * 9) + UP * 6, { tx = "VUUUSH!", c = c, size = 1.3 })
				S.show("smoke", me.pos + d * 6 + UP, { c = WIND, n = 5, r = 3 })
				S.cone(me, me.pos, d, 18, 55, 6 * k, { knock = 50, up = 12, fx = item.fx, bag = rec })
				if top then
					top:close(0.4)
				end
			end },
			{ 3.2, function()
				me.parking = nil
				if top then
					S.remove(top.part)
				end
				S.release(me)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 26,
				pause = 3.2,
				next = G.now() + 0.6,
				fn = function(me, target)
					return park(me, target, rec)
				end,
			}
		end,
	}
end
