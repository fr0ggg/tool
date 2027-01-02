-- FOLLETTO DI FUOCO (stella M, summon): i due spiritelli svolazzano e sputano fiammelle come sempre. Ogni
-- tanto uno fa lo scherzo del PIEDE CALDO: "SHHH..." si avvicina in punta di piedi alle spalle del nemico,
-- pianta per terra accanto alla sua scarpa un fiammiferone gigante (cerchio d'avviso) e lo sfrega:
-- "FSST!". Il nemico saltella tre volte sul posto, "AHI! AHIA! SCOTTA!", poi il folletto soffia: "FIUUU!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STICK = Color3.fromRGB(235, 205, 150)
	local HEAD = Color3.fromRGB(200, 30, 30)
	local FIRE = Color3.fromRGB(255, 150, 30)
	local CRY = { "AHI!", "AHIA!", "SCOTTA!" }

	local function hotfoot(me, t, rec)
		if (rec.piede or 0) > G.now() or not (me.alive and t and t.alive and S.alive(rec)) then
			return false
		end
		rec.piede = G.now() + 3.2
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or FIRE)
		S.hold(me, 2.8)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local B = S.ground(P + d * 2.6)
		local M = S.ground(P + side * 1.2 + d * 0.6)
		local O = me.pos
		S.say(me.model, "SHHH...", c, 0.8)
		S.anim(0.5, function(a)
			if me.alive then
				me.pos = S.ground(O:Lerp(B, a)) + UP * (math.abs(math.sin(a * math.pi * 4)) * 0.4)
				me.facing = -d
			end
		end)
		local life = 2.9
		local stick = S.part({ size = Vector3.new(0.35, 3.2, 0.35), color = STICK, mat = "Wood", life = life })
		local head = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = HEAD, life = life })
		local flame = S.part({ shape = "Ball", size = Vector3.new(0.2, 0.2, 0.2), color = c, neon = true, transp = 1, life = life })
		local st = { rise = 0, fl = 0 }
		S.loop(function(dt, tt)
			if not stick.Parent then
				return false
			end
			local top = M + UP * (3.2 * st.rise)
			stick.CFrame = CFrame.new(top - UP * 1.6)
			if head.Parent then
				head.CFrame = CFrame.new(top + UP * 0.3)
			end
			if flame.Parent and st.fl > 0 then
				local s = (1.2 + math.sin(tt * 30) * 0.2) * st.fl
				flame.Size = Vector3.new(s, s * 1.4, s)
				flame.Transparency = 0.15
				flame.CFrame = CFrame.new(top + UP * (0.6 + s * 0.4))
			end
			return true
		end, life)
		S.seq({
			{ 0.5, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.anim(0.3, function(a)
					st.rise = S.ease.back(a)
				end)
				S.warn(P, 3.6, 1.4, c)
				S.show("glyphs", P + UP * 5, { tx = "?", c = c, n = 2 })
			end },
			{ 1.0, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				st.fl = 1
				S.show("label", M + UP * 5, { tx = "FSST!", c = c, size = 1 })
				S.show("sparkle", M + UP * 3.5, { c = c, n = 6 })
			end },
			{ 1.4, function()
				if S.alive(rec) then
					S.warn(P, 3.6, 0.8, c)
				end
			end },
		})
		for i = 1, 3 do
			G.after(1.05 + i * 0.35, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * (5 + i * 0.6), { tx = CRY[i], c = c, size = 0.8 + i * 0.15 })
				S.fx("pop", { c = c, pos = P + UP * 0.5, r = 2.5 })
				S.hit(me, P, 3.6, 4 * k, { knock = 2, up = 16, burn = 1, fx = item.fx, bag = rec })
			end, "folletto saltello")
		end
		G.after(2.4, function()
			if flame.Parent then
				S.say(me.model, "FIUUU!", c, 0.6)
				S.fade(flame, 0.2)
				S.show("smoke", M + UP * 3.5, { c = Color3.fromRGB(120, 120, 120), n = 4 })
			end
			G.after(0.3, function()
				S.fade(stick, 0.2)
				S.fade(head, 0.2)
			end, "folletto via")
		end, "folletto soffio")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 6, range = 35, pause = 2.6, next = G.now() + 0.5, fn = function(me, t)
				return hotfoot(me, t, rec)
			end }
		end,
	}
end
