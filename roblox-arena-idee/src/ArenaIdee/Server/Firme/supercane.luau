-- SUPERCANE (stella C): il cagnolino eroe arriva col mantello che sventola sulla schiena. La sua mossa:
-- si impenna sulle zampe dietro ("GRRR...", tre cerchi in fila davanti = avviso) e abbaia un'ONDA
-- D'URTO: tre anelli che si allargano e spingono via. Poi "RIPORTO!": vola a zampe tese sul nemico
-- (cerchio d'avviso), gli strappa al volo un bastoncino luminoso come fosse il suo colpo, e torna da
-- te col bastoncino in bocca: lo lascia ai tuoi piedi e il bastoncino si scioglie in scintille che ti
-- curano un po'. "BRAVO CANE!"
-- (L'idea di acchiappare i veri proiettili nemici non si puo' fare: manca un attrezzo per leggerli.)
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(220, 40, 50)
	local GOLD = Color3.fromRGB(255, 215, 70)
	local SKY = Color3.fromRGB(190, 225, 255)

	local function okM(me)
		return me and me.alive and me.model and me.model.Parent
	end

	-- mantello: due teli sulla schiena che sventolano (piu' piatti e veloci quando vola)
	local function cape(me, rec)
		local model = me.model
		local c = rec.item.colors[2] or RED
		local h = S.height(model)
		local a = S.part({ size = Vector3.new(h * 0.45, 0.1, h * 0.45), color = c, mat = "Fabric", life = 30 })
		local b = S.part({ size = Vector3.new(h * 0.5, 0.1, h * 0.35), color = c, mat = "Fabric", life = 30 })
		S.loop(function(dt, t)
			if not (okM(me) and S.alive(rec) and a.Parent) then
				S.remove(a)
				S.remove(b)
				return false
			end
			local fast = me.flying and 26 or 9
			local lift = me.flying and 0.05 or 0.35
			local w = math.sin(t * fast) * 0.18
			local hinge = S.cf(model) * CFrame.new(0, h * 0.68, -h * 0.05)
			local ca = hinge * CFrame.Angles(-lift + w, 0, 0) * CFrame.new(0, 0, h * 0.22)
			a.CFrame = ca
			b.CFrame = ca * CFrame.new(0, 0, h * 0.22) * CFrame.Angles(-lift * 0.6 + w * 1.6, 0, 0) * CFrame.new(0, 0, h * 0.17)
			return true
		end, 30)
	end

	local function paws(model, up)
		local r = up and math.rad(-65) or 0
		S.pose(model, "LegFL", CFrame.Angles(r, 0, 0), 0.15)
		S.pose(model, "LegFR", CFrame.Angles(r, 0, 0), 0.15)
	end

	local function move(me, t, rec)
		local model = me.model
		if not (okM(me) and t and t.alive and S.alive(rec)) or me.busy then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, SKY)
		local home = me.pos
		local dir = G.flatDir(home, G.pos(t))
		me.facing = dir
		me.busy = true
		S.hold(me, 3)

		-- 1) si impenna: avviso a terra lungo l'onda
		paws(model, true)
		S.pose(model, "Head", CFrame.Angles(math.rad(25), 0, 0), 0.2)
		S.say(model, "GRRR...", GOLD, 0.7)
		for i = 1, 3 do
			S.warn(S.ground(home + dir * (4 * i)), 2 + i, 0.7, c)
		end

		S.seq({
			-- 2) l'abbaio: onda d'urto ad anelli
			{ 0.7, function()
				if not (okM(me) and S.alive(rec)) then
					me.busy = nil
					return
				end
				S.pose(model, "Jaw", CFrame.Angles(math.rad(35), 0, 0), 0.08)
				S.show("label", me.pos + UP * 5, { tx = "BAU!!", c = GOLD })
				local from = me.pos + UP * (S.height(model) * 0.6)
				for i = 0, 2 do
					local ring = S.part({ size = Vector3.new(0.3, 2, 2), cf = CFrame.lookAt(from, from + dir) * CFrame.Angles(0, math.pi / 2, 0), shape = "Cylinder", color = c, neon = true, transp = 0.4, life = 0.9 })
					S.seq({ { i * 0.1, function()
						S.anim(0.5, function(a)
							if ring.Parent then
								local p = from + dir * (14 * a)
								local s = 2 + 8 * a
								ring.Size = Vector3.new(0.3, s, s)
								ring.CFrame = CFrame.lookAt(p, p + dir) * CFrame.Angles(0, math.pi / 2, 0)
								ring.Transparency = 0.4 + 0.6 * a
							end
						end, function()
							S.remove(ring)
						end)
					end } })
				end
				S.cone(me, me.pos, dir, 15, 55, 6 * k, { knock = 45, fx = item.fx, bag = rec })
				S.shake(me.pos, 1)
			end },
			-- 3) "RIPORTO!": cerchio sotto il nemico, poi vola a zampe tese
			{ 1.05, function()
				if not (okM(me) and S.alive(rec) and t.alive) then
					me.busy = nil
					paws(model, false)
					return
				end
				S.pose(model, "Jaw", CFrame.new(), 0.1)
				local land = S.ground(G.pos(t))
				S.say(model, "RIPORTO!", RED, 0.8)
				S.warn(land, 3.5, 0.6, GOLD)
				local from = me.pos
				me.flying = true
				S.fx("dash", { model = model, c = RED })
				S.anim(0.6, function(a)
					if okM(me) then
						me.pos = S.ground(from:Lerp(land, S.ease.inOut(a)))
						me.hover = math.sin(a * math.pi) * 5
						me.facing = G.flatDir(from, land)
					end
				end, function()
					if not (okM(me) and S.alive(rec)) then
						me.busy = nil
						return
					end
					-- strappa il bastoncino
					local n = S.hit(me, land, 3.5, 5 * k, { knock = 15, fx = item.fx, bag = rec })
					S.show("label", land + UP * 4, { tx = n > 0 and "ACCHIAPPATO!" or "MANCATO?", c = GOLD })
					local stick = S.part({ size = Vector3.new(0.3, 0.3, 2.2), color = GOLD, neon = true, life = 1.6 })
					-- 4) torna da te col bastoncino in bocca
					local o = S.owner(rec)
					local back = from
					if o and o.alive then
						back = S.ground(G.pos(o) + G.flatDir(G.pos(o), land) * 3)
					end
					local start = me.pos
					S.anim(0.65, function(a)
						if okM(me) then
							me.pos = S.ground(start:Lerp(back, S.ease.out(a)))
							me.hover = math.sin(a * math.pi) * 3
							me.facing = G.flatDir(start, back)
							if stick.Parent then
								local f = me.facing or dir
								local p = me.pos + UP * (me.hover + S.height(model) * 0.55) + f * (S.height(model) * 0.55)
								stick.CFrame = CFrame.lookAt(p, p + Vector3.new(-f.Z, 0, f.X))
							end
						end
					end, function()
						me.flying = nil
						me.hover = 0
						me.busy = nil
						paws(model, false)
						S.pose(model, "Head", CFrame.new(), 0.2)
						if stick.Parent then
							local p = stick.Position
							S.fly(stick, p, S.ground(p) + UP * 0.2, 0.3, 1, function()
								S.show("sparkle", S.ground(p), { c = GOLD, n = 10 })
								S.fade(stick, 0.2)
							end)
						end
						if o and o.alive and S.alive(rec) then
							G.heal(o, 6 * k)
							S.say(o.model, "BRAVO CANE!", GOLD, 0.9)
						end
						-- scodinzola contento
						for i = 1, 4 do
							S.seq({ { (i - 1) * 0.12, function()
								if okM(me) then
									S.pose(model, "Tail", CFrame.Angles(0, math.rad(i % 2 == 0 and -35 or 35), 0), 0.1)
								end
							end } })
						end
					end)
				end)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			cape(u, rec)
			S.say(u.model, "BAU! ARRIVO!", GOLD, 1)
			u.special = {
				every = 6,
				range = 24,
				pause = 2.8,
				fn = function(me, t)
					return move(me, t, rec)
				end,
			}
		end,
	}
end
