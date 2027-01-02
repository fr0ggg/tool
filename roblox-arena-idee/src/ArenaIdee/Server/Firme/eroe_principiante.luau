-- EROE PRINCIPIANTE (stella Q, summon): il novellino carica i nemici e se cade lascia monete, come sempre.
-- Ogni tanto prova il suo PRIMO VOLO: "PRONTI... PARTENZA..." prende la rincorsa, ma il mantello gli finisce
-- sulla testa e rotola fino al nemico come una palla (cerchio d'avviso): "OPS! SCUSA!". Riprova: "ORA VOLO
-- DAVVERO!", schizza in alto, agita le braccia... e ricade di pancia sul nemico. Pollice in su: "CE L'HO FATTA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LIME = Color3.fromRGB(150, 230, 90)
	local CAPE = Color3.fromRGB(220, 60, 60)
	local GOLD = Color3.fromRGB(255, 205, 60)

	local function flight(me, t, rec)
		if not (t and t.alive and me.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cL = item.colors[1] or LIME
		local cC = item.colors[2] or CAPE
		local c = G.fxColor(item.fx, cL)
		local P = S.ground(G.pos(t))
		local start = me.pos
		local d = G.flatDir(start, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, 1)
		end
		local stop = S.ground(P - d * 2)
		S.hold(me, 3.1)
		me.facing = d
		S.say(me.model, "PRONTI... PARTENZA...", cL, 0.7)
		-- il mantello: dietro la schiena, poi sulla testa
		local cape = S.part({ size = Vector3.new(1.8, 2.4, 0.2), color = cC, life = 3.1 })
		local st = { flip = 0, roll = 0 }
		S.loop(function(dt, tt)
			if not (cape.Parent and me.alive) then
				return false
			end
			local p = G.pos(me)
			local F = CFrame.lookAt(p, p + d)
			local back = F * CFrame.new(0, 0.6, 1) * CFrame.Angles(-0.25 - math.sin(tt * 14) * 0.15, 0, 0)
			local head = F * CFrame.new(0, 2.6, 0) * CFrame.Angles(math.pi / 2 + st.roll, 0, 0)
			cape.CFrame = back:Lerp(head, st.flip)
			return true
		end, 3.1)
		S.warn(P, 3.5, 1.15, c)
		local mid = start:Lerp(stop, 0.45)
		S.anim(0.6, function(a)
			if me.alive then
				me.pos = S.ground(start:Lerp(mid, a))
			end
		end)
		S.seq({
			{ 0.6, function()
				if not me.alive then
					return
				end
				S.say(me.model, "OPS!", cC, 0.5)
				S.anim(0.2, function(a)
					st.flip = a
				end)
				S.anim(0.55, function(a)
					if me.alive then
						me.pos = S.ground(mid:Lerp(stop, a))
						me.hover = math.abs(math.sin(a * math.pi * 3)) * 1.5
						st.roll = a * math.pi * 6
					end
				end, function()
					me.hover = 0
				end)
				S.show("smoke", G.pos(me), { c = Color3.fromRGB(210, 200, 180), n = 4 })
			end },
			{ 1.15, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 6, { tx = "SCUSA!", c = cC, size = 1.1 })
				S.show("glyphs", P + UP * 4, { tx = "*", c = GOLD, n = 5, mode = "orbit" })
				S.hit(me, P, 3.5, 4 * k, { knock = 12, stun = 0.6, fx = item.fx, bag = rec })
				S.anim(0.2, function(a)
					st.flip = 1 - a
					st.roll = 0
				end)
			end },
			{ 1.35, function()
				if not me.alive then
					return
				end
				S.say(me.model, "ORA VOLO DAVVERO!", cL, 0.8)
				S.warn(P, 3.5, 0.95, c)
				S.anim(0.5, function(a)
					if me.alive then
						me.hover = 10 * S.ease.out(a)
					end
				end)
			end },
			{ 1.85, function()
				if not me.alive then
					return
				end
				S.show("glyphs", G.pos(me) + UP * 3, { tx = "!?", c = cL, n = 4, mode = "burst" })
				S.say(me.model, "UH-OH...", cL, 0.5)
				local p0 = me.pos
				S.anim(0.45, function(a)
					if me.alive then
						me.pos = S.ground(p0:Lerp(P, a * 0.7))
						me.hover = 10 * (1 - a * a)
					end
				end, function()
					me.hover = 0
				end)
			end },
			{ 2.3, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 7, { tx = "SPANCIATA!", c = cL, size = 1.3 })
				S.fx("thud", { pos = P, r = 3.5 })
				S.shake(P, 0.4)
				S.hit(me, P, 3.5, 6 * k, { knock = 6, up = 18, fx = item.fx, bag = rec })
			end },
			{ 2.65, function()
				if not me.alive then
					return
				end
				S.say(me.model, "CE L'HO FATTA!", GOLD, 0.9)
				S.show("confetti", G.pos(me) + UP * 3, { c = cL, c2 = GOLD, n = 10 })
				S.fade(cape, 0.4)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 28,
				pause = 3.1,
				fn = function(me, t)
					return flight(me, t, rec)
				end,
			}
		end,
	}
end
