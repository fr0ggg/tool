-- TRENINO (stella G, summon): i trenini caricano alle caviglie come sempre. Ogni tanto pero' accanto al
-- nemico spunta un PASSAGGIO A LIVELLO giocattolo: le luci rosse lampeggiano "DIN DIN DIN!", la sbarra a
-- strisce si abbassa e per terra si accendono i binari che gli passano sotto. Poi il trenino arriva a tutto
-- vapore fischiando "TUUU!" e travolge chi e' rimasto sui binari; la sbarra si rialza: "VIA LIBERA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(230, 40, 40)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local WOOD = Color3.fromRGB(120, 80, 45)

	local function crossing(me, t, rec)
		if me.busy or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(255, 220, 60))
		-- mira bloccata: i binari passano sotto il nemico, nella direzione da cui arriva il trenino
		local P = S.ground(G.pos(t))
		local d = G.flatDir(G.pos(me), P)
		if d.Magnitude < 0.5 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 15
		local A = S.ground(P - d * L)
		local B = S.ground(P + d * L)
		me.busy = true
		S.hold(me, 2.6)
		local tcf = S.face(P + UP * 0.08, d)
		for i = -1, 1, 2 do
			S.part({ size = Vector3.new(0.25, 0.15, L * 2), cf = tcf * CFrame.new(i * 1.2, 0, 0), color = c, neon = true, transp = 0.25, life = 2.3 })
		end
		for i = 1, 5 do
			S.part({ size = Vector3.new(3.4, 0.12, 0.5), cf = tcf * CFrame.new(0, -0.03, (i - 3) * L * 0.35), color = WOOD, mat = "Wood", life = 2.3 })
		end
		S.warn(P, 3, 1, c)
		-- il passaggio a livello: palo, due luci e la sbarra a strisce
		local foot = S.ground(P + side * 3.4 - d * 2.5)
		local top = foot + UP * 3.6
		local post = S.part({ size = Vector3.new(0.5, 3.8, 0.5), cf = CFrame.new(foot + UP * 1.9), color = WHITE, life = 2.9 })
		local lamps = {}
		for i = 1, 2 do
			lamps[i] = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), cf = CFrame.new(top + UP * 0.2 + d * ((i - 1.5) * 0.9)), color = RED, neon = true, life = 2.9 })
		end
		local bar = S.part({ size = Vector3.new(0.35, 0.35, 5.2), color = WHITE, life = 2.9 })
		local stripes = {}
		for i = 1, 2 do
			stripes[i] = S.part({ size = Vector3.new(0.4, 0.4, 0.8), color = RED, life = 2.9 })
		end
		local pivot = CFrame.lookAt(top, top - side)
		local ang = math.pi / 2
		S.say(post, "DIN DIN DIN!", RED, 1.1)
		S.loop(function(dt, tt)
			if not bar.Parent then
				return false
			end
			local cf = pivot * CFrame.Angles(ang, 0, 0) * CFrame.new(0, 0, -2.6)
			bar.CFrame = cf
			stripes[1].CFrame = cf * CFrame.new(0, 0, -1.2)
			stripes[2].CFrame = cf * CFrame.new(0, 0, 1.2)
			local on = math.floor(tt * 6) % 2
			lamps[1].Transparency = on == 0 and 0 or 0.8
			lamps[2].Transparency = on == 1 and 0 or 0.8
			return tt < 2.9
		end, 3)
		S.seq({
			-- la sbarra si abbassa mentre il trenino va all'inizio dei binari
			{ 0.2, function()
				S.anim(0.4, function(a)
					ang = (math.pi / 2) * (1 - S.ease.out(a))
				end)
				local from = me.pos
				S.anim(0.6, function(a)
					if me.alive then
						me.pos = S.ground(from:Lerp(A, S.ease.inOut(a)))
						me.facing = d
					end
				end)
			end },
			-- a tutto vapore
			{ 1.0, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("label", A + UP * 5, { tx = "TUUU!", c = WHITE, size = 1.1 })
				S.show("smoke", A + UP * 3, { c = Color3.fromRGB(220, 220, 220), n = 4 })
				local seen = {}
				local last = A
				S.anim(0.45, function(a)
					if not me.alive then
						return
					end
					local p = A:Lerp(B, a)
					me.pos = S.ground(p)
					me.facing = d
					S.sweep(me, last + UP * 1.5, p + UP * 1.5, 2.2, 10 * k, { knock = 40, up = 14, fx = item.fx, bag = rec }, seen)
					last = p
				end, function()
					S.shake(B, 0.6)
				end)
			end },
			{ 1.7, function()
				S.anim(0.4, function(a)
					ang = (math.pi / 2) * S.ease.back(a)
				end)
				if post.Parent then
					S.say(post, "VIA LIBERA!", Color3.fromRGB(80, 220, 90), 0.9)
				end
			end },
			{ 2.3, function()
				me.busy = nil
				S.release(me)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 30,
				pause = 0.6,
				next = G.now() + 0.4,
				fn = function(me, t)
					return crossing(me, t, rec)
				end,
			}
		end,
	}
end
