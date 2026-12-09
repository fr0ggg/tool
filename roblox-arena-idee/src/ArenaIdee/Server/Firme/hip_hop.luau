-- HIP HOP (stella P, summon): i due ballerini di strada che fanno le capriole addosso restano. Ogni tanto
-- pero' uno si ferma e tira fuori lo STEREO PORTATILE: "SENTI QUESTA BASE!". Lo stereo vola e si posa
-- davanti al nemico (il cerchio e' l'avviso), le due casse pompano "BUM... TSS...", poi lo sportellino
-- salta e ne schizza fuori la CASSETTA: il nastro si srotola e gli gira attorno, "SROTOLA!", lo lega
-- tutto e con lo strappo finale, "ZIP!", lo fa girare in aria come una trottola.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 200, 50)
	local BLACK = Color3.fromRGB(25, 25, 30)
	local SILVER = Color3.fromRGB(200, 200, 210)
	local TAPE = Color3.fromRGB(70, 45, 30)

	local function beat(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cG = item.colors[1] or GOLD
		local cB = item.colors[2] or BLACK
		local c = G.fxColor(item.fx, cG)
		S.hold(me, 1.2)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, 1)
		end
		local Q = P - d * 3.5
		local L = 3.2
		local box = S.part({ size = Vector3.new(3.6, 2, 1.2), color = cB, life = L })
		local spk = {}
		for i = 1, 2 do
			spk[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.5, 1.5), color = SILVER, mat = "Metal", life = L })
		end
		local handle = S.part({ size = Vector3.new(2.6, 0.25, 0.25), color = cG, life = L })
		local tape = S.part({ size = Vector3.new(1.3, 0.8, 0.25), color = cG, life = L })
		local ring = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 0.2, 0.2), color = TAPE, transp = 1, life = L })
		local st = { pos = me.pos + UP * 4, pump = 0, tape = nil, wrap = 0 }
		local face = CFrame.lookAt(Vector3.new(), d)
		S.loop(function(dt, tt)
			if not box.Parent then
				return false
			end
			local cf = CFrame.new(st.pos) * face
			box.CFrame = cf
			local p = 1 + st.pump * math.abs(math.sin(tt * 14)) * 0.45
			for i = 1, 2 do
				spk[i].Size = Vector3.new(0.3, 1.5 * p, 1.5 * p)
				spk[i].CFrame = cf * CFrame.new((i == 1) and -1.05 or 1.05, 0, -0.62) * CFrame.Angles(0, math.pi / 2, 0)
			end
			handle.CFrame = cf * CFrame.new(0, 1.3, 0)
			if st.tape then
				tape.CFrame = CFrame.new(st.tape) * CFrame.Angles(0, tt * 9, 0)
			else
				tape.CFrame = cf * CFrame.new(0, 0.3, -0.62)
			end
			if st.wrap > 0 then
				local h = G.pos(t) + UP * 1.5
				if not t.alive then
					h = P + UP * 1.5
				end
				ring.Size = Vector3.new(1.4 * st.wrap, 3.4, 3.4)
				ring.CFrame = CFrame.new(h) * CFrame.Angles(0, tt * 6, math.pi / 2)
			end
			return true
		end, L)
		S.say(model, "SENTI QUESTA BASE!", cG, 0.7)
		S.warn(P, 4, 1.0, c)
		local from = st.pos
		S.anim(0.5, function(a)
			st.pos = from:Lerp(Q + UP * 1, a) + UP * (5 * 4 * a * (1 - a))
		end)
		S.seq({
			{ 0.6, function()
				st.pump = 1
				S.show("label", Q + UP * 4, { tx = "BUM...", c = cG, size = 0.9 })
				S.show("ring", Q, { c = cG, r = 6, n = 2 })
			end },
			{ 1.0, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("label", Q + UP * 4.5, { tx = "TSS...", c = SILVER, size = 0.8 })
				S.hit(me, P, 4, 4 * k, { knock = 4, slow = 1.2, fx = item.fx, bag = rec })
			end },
			{ 1.35, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				st.pump = 0
				S.show("label", Q + UP * 4, { tx = "CLAC!", c = cG, size = 0.8 })
				local a0 = st.pos + UP * 0.3
				S.anim(0.35, function(a)
					st.tape = a0:Lerp(P + UP * 1.5, a) + UP * (3 * 4 * a * (1 - a))
				end, function()
					ring.Transparency = 0
					S.say(P + UP * 6, "SROTOLA!", TAPE, 0.6)
					S.anim(0.4, function(a)
						st.wrap = a
					end)
				end)
				P = S.ground(t.alive and G.pos(t) or P)
				S.warn(P, 4, 0.9, c)
			end },
			{ 2.25, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				st.wrap = 0
				ring.Transparency = 1
				tape.Transparency = 1
				S.show("label", P + UP * 6, { tx = "ZIP!", c = c, size = 1.3 })
				S.show("props", P + UP * 2, { mode = "cyl", c = TAPE, c2 = cG, n = 8, size = 0.4 })
				local _, list = S.hit(me, P, 4, 7 * k, { knock = 6, up = 14, stun = 0.5, fx = item.fx, bag = rec })
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1.2)
					S.show("glyphs", list[i].u, { tx = "@", c = cG, n = 5, mode = "swirl" })
				end
			end },
			{ 2.7, function()
				S.fade(box, 0.4)
				S.fade(handle, 0.4)
				for i = 1, 2 do
					S.fade(spk[i], 0.4)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			if not u.model then
				return
			end
			-- i due ballerini non tirano fuori lo stereo nello stesso momento
			rec.hipN = (rec.hipN or 0) + 1
			local delay = 0.4 + (rec.hipN - 1) * 3
			u.special = {
				every = 7,
				range = 30,
				pause = 1.2,
				next = G.now() + delay,
				fn = function(me, t)
					return beat(me, t, rec)
				end,
			}
		end,
	}
end
