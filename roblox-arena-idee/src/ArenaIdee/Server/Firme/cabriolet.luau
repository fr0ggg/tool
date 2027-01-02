-- CABRIOLET (stella J, cavalcatura): la decappottabile carica e fa volare tutti come sempre. Ogni tanto
-- pero' decide di PARCHEGGIARE: si gira e fa retromarcia verso il nemico, ma si ferma sempre a qualche passo
-- da lui, "PER UN SOFFIO!". I sensori suonano sempre piu' in fretta, "BIP... BIP.. BIP.", e ogni BIP esce dal
-- paraurti come un anello di suono che vola fino a lui e lo spintona (il cerchio e' l'avviso); il lungo
-- "BIIIIII!" e' un'onda grossa. Poi la capote si ripiega, "CAPELLI AL VENTO!", e la folata lo porta via: "VUUUSH!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WIND = Color3.fromRGB(200, 240, 255)
	local BEEPS = { { 0.6, "BIP...", Color3.fromRGB(90, 220, 90) }, { 1.0, "BIP..", Color3.fromRGB(180, 220, 60) },
		{ 1.3, "BIP.", Color3.fromRGB(255, 200, 40) }, { 1.75, "BIIIIII!", Color3.fromRGB(240, 50, 40) } }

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
		S.hold(me, 3.3)
		local P = S.ground(G.pos(t))
		local A0 = me.pos
		local d = G.flatDir(A0, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		-- si ferma col paraurti a ~6 passi dal nemico: non lo tocca mai (e se e' gia' vicino non si avvicina)
		local gap = Vector3.new(P.X - A0.X, 0, P.Z - A0.Z).Magnitude
		local stop = 6 + h * 0.6
		local A1 = S.ground(A0 + d * math.max(0, gap - stop))
		S.say(model, "PARCHEGGIO!", c, 0.7)
		S.warn(P, 3.5, 2.0, BEEPS[4][3])
		S.anim(0.3, function(a)
			if me.alive then
				me.facing = d * math.cos(a * math.pi) + side * math.sin(a * math.pi)
			end
		end)
		G.after(0.3, function()
			S.anim(1.3, function(a)
				if me.alive then
					me.pos = S.ground(A0:Lerp(A1, a * a * (3 - 2 * a)))
					me.facing = -d
				end
			end)
		end, "cabriolet")
		-- ogni BIP: un anello di suono che parte dal paraurti e arriva sul nemico
		for i = 1, #BEEPS do
			local b = BEEPS[i]
			local big = (i == #BEEPS)
			G.after(b[1], function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local rear = me.pos + d * (h * 0.6) + UP * 1.5
				S.show("label", rear + UP * 2, { tx = b[2], c = b[3], size = big and 1.2 or 0.8 })
				local ring = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.5, 1.5), color = b[3], neon = true, transp = 0.3, life = 0.5 })
				local to = P + UP * 1.5
				S.anim(0.3, function(a)
					local r = 1.5 + a * (big and 6 or 3)
					ring.Size = Vector3.new(0.3, r, r)
					local p = rear:Lerp(to, a)
					ring.CFrame = CFrame.lookAt(p, p + d) * CFrame.Angles(0, math.pi / 2, 0)
				end, function()
					S.fade(ring, 0.15)
					if not (me.alive and S.alive(rec)) then
						return
					end
					S.show("ring", P + UP, { c = b[3], r = big and 4 or 2.5, dur = 0.3 })
					S.hit(me, P - d * 1.5, big and 4 or 3, (big and 4 or 2) * k, { knock = big and 14 or 5, stun = big and 0.4 or nil, fx = item.fx, bag = rec })
				end)
			end, "cabriolet bip")
		end
		local top
		S.seq({
			{ 1.65, function()
				if model.Parent then
					S.say(model, "PER UN SOFFIO!", c, 0.6)
				end
			end },
			{ 2.15, function()
				if not (me.alive and S.alive(rec) and model.Parent) then
					return
				end
				top = S.lid(model, { size = Vector3.new(h * 1.1, 0.25, h * 0.9), pos = Vector3.new(0, h * 0.95, h * 0.1),
					hinge = Vector3.new(0, 0, h * 0.45), color = item.colors[3] or Color3.fromRGB(120, 80, 50) })
				top:open(0.35, -150)
				S.say(model, "CAPELLI AL VENTO!", c, 0.6)
				S.fx("cone", { c = c, dir = d, from = me.pos + UP * 1.5, range = 18 })
				S.warn(P, 4.5, 0.6, c)
			end },
			{ 2.75, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 6, { tx = "VUUUSH!", c = c, size = 1.3 })
				S.show("smoke", P + UP, { c = WIND, n = 5, r = 3 })
				S.cone(me, me.pos, d, math.min(gap, stop) + 6, 50, 6 * k, { knock = 50, up = 12, fx = item.fx, bag = rec })
				if top then
					top:close(0.4)
				end
			end },
			{ 3.3, function()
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
				pause = 3.3,
				next = G.now() + 0.6,
				fn = function(me, target)
					return park(me, target, rec)
				end,
			}
		end,
	}
end
