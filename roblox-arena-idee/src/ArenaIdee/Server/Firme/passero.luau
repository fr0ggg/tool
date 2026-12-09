-- PASSERO (stella H, evocazione): lo stormo becca come sempre. Ogni tanto sopra il nemico spuntano due
-- pali con un filo teso in mezzo: tutti i passerotti ci si posano in fila, "CIP! CIP! CIP!", e il filo si
-- piega sempre di piu' sotto il loro peso (la striscia a terra e' l'avviso). Poi "VIA!": volano via tutti
-- insieme e il filo scatta come un elastico, "TWANG!", frustando chi c'e' sotto e lanciandolo in alto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local POLE = Color3.fromRGB(120, 85, 55)
	local WIRE = Color3.fromRGB(40, 40, 45)

	local function wire(me, t, rec)
		if rec.wireBusy or not (t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 210, 90))
		rec.wireBusy = true
		local P = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, P)
		local side = Vector3.new(-d.Z, 0, d.X)
		local A, B = P - side * 7, P + side * 7
		local H = 7
		local st = { sag = 0 }
		local poles = {}
		for i, p in ipairs({ A, B }) do
			poles[i] = S.part({ shape = "Cylinder", size = Vector3.new(H, 0.5, 0.5), color = POLE, mat = "Wood", life = 3.4,
				cf = CFrame.new(p + UP * (H / 2)) * CFrame.Angles(0, 0, math.rad(90)) })
		end
		local w1 = S.part({ size = Vector3.new(0.15, 0.15, 7), color = WIRE, life = 3.4 })
		local w2 = S.part({ size = Vector3.new(0.15, 0.15, 7), color = WIRE, life = 3.4 })
		local strip = S.part({ size = Vector3.new(14, 0.1, 2.5), color = c, neon = true, transp = 0.55, life = 2,
			cf = S.face(P + UP * 0.06, d) })
		local function put()
			local a, b = A + UP * H, B + UP * H
			local m = P + UP * (H - st.sag)
			if w1.Parent then
				w1.Size = Vector3.new(0.15, 0.15, (m - a).Magnitude)
				w1.CFrame = CFrame.lookAt((a + m) / 2, m)
				w2.Size = Vector3.new(0.15, 0.15, (m - b).Magnitude)
				w2.CFrame = CFrame.lookAt((b + m) / 2, m)
			end
			return a, b, m
		end
		put()
		S.fx("build", { c = POLE, pos = P, r = 7 })
		S.warn(P, 4, 1.7, c)
		-- tutti sul filo
		local birds = {}
		for i = 1, #rec.units do
			local b = rec.units[i]
			if b.alive and b.model and b.model.Parent then
				birds[#birds + 1] = b
			end
		end
		local n = #birds
		for i = 1, n do
			local b = birds[i]
			S.hold(b, 2)
			local f = (i - 0.5) / n
			local spot = A:Lerp(B, f)
			local bf, bh = b.pos, b.hover or 5
			S.anim(0.45, function(a)
				if b.alive then
					b.pos = bf:Lerp(spot, S.ease.out(a))
					b.hover = bh + (H + 0.6 - bh) * a
					b.facing = -d
				end
			end)
			G.after(0.5 + i * 0.15, function()
				if b.alive and b.model and b.model.Parent then
					S.say(b.model, "CIP!", c, 0.5)
				end
			end, "passero")
		end
		-- il filo si piega sotto il peso
		S.anim(1.4, function(a)
			st.sag = 3.5 * a
			put()
			for i = 1, n do
				local b = birds[i]
				if b.alive and b.heldBy then
					local f = (i - 0.5) / n
					b.hover = H + 0.6 - st.sag * (1 - math.abs(f * 2 - 1))
				end
			end
		end)
		S.seq({
			{ 1.75, function()
				if not S.alive(rec) then
					return
				end
				S.say(P + UP * (H + 3), "VIA!", c, 0.6)
				for i = 1, n do
					local b = birds[i]
					if b.alive then
						S.release(b)
						b.hover = 9
					end
				end
				-- lo scatto del filo
				S.anim(0.25, function(a)
					st.sag = 3.5 - 7 * math.sin(a * math.pi) - 3.5 * a
					put()
				end, function()
					st.sag = 0
					put()
				end)
			end },
			{ 1.9, function()
				if not S.alive(rec) then
					return
				end
				S.show("label", P + UP * 5, { tx = "TWANG!", c = Color3.new(1, 1, 1), size = 1.2 })
				S.show("shake", P, { r = 14, size = 0.5 })
				S.line(me, A + UP * 2, B + UP * 2, 2.5, 9 * k, { knock = 10, up = 30, fx = item.fx, bag = rec })
				S.show("props", P + UP * 2, { mode = "wedge", c = Color3.fromRGB(150, 110, 70), n = 8, size = 0.3 })
			end },
			{ 2.6, function()
				for i = 1, 2 do
					if poles[i].Parent then
						S.fade(poles[i], 0.5)
					end
				end
				S.fade(w1, 0.5)
				S.fade(w2, 0.5)
				rec.wireBusy = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 10,
				range = 40,
				next = G.now() + 0.6,
				fn = function(me, t)
					return wire(me, t, rec)
				end,
			}
		end,
	}
end
