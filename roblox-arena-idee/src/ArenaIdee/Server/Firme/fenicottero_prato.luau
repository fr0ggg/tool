-- FENICOTTERO DA PRATO (stella N, summon): i due fenicotteri di plastica piantati nel prato fanno da
-- esca come sempre. Ma uno ogni tanto si offende: "SONO UN UCCELLO VERO!" e sbatte le ali per volare...
-- niente, e' piantato. Allora accanto a lui salta fuori il gemello su una MOLLA da giardino, che si
-- schiaccia, si schiaccia (il cerchio rosa e' dove atterra) e "BOING!": il gemello vola a giravolte e
-- si pianta a testa in giu' sul nemico, "TOC!", tra le piume rosa. Poi, con le zampe all'aria: "...SONO
-- DI PLASTICA."
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 105, 180)
	local STEEL = Color3.fromRGB(190, 195, 205)

	local function boing(me, t, rec)
		if rec.fenBusy or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		rec.fenBusy = true
		local item = rec.item
		local k = S.mul(item)
		local cP = item.colors[1] or PINK
		local c = G.fxColor(item.fx, cP)
		local M = S.ground(G.pos(me))
		local P = S.ground(G.pos(t))
		local d = G.flatDir(M, P)
		local side = Vector3.new(-d.Z, 0, d.X)
		local B = M + side * 3
		local h = 3.6
		S.say(me.model, "SONO UN UCCELLO VERO!", cP, 0.9)
		for i = 0, 3 do
			G.after(i * 0.16, function()
				if me.model and me.model.Parent then
					local up = (i % 2 == 0)
					S.pose(me.model, "WingL", CFrame.Angles(0, 0, up and -1 or 0.2), 0.12)
					S.pose(me.model, "WingR", CFrame.Angles(0, 0, up and 1 or -0.2), 0.12)
				end
			end, "fenicottero ali")
		end
		local twin = S.model(item, { height = h })
		S.remove(twin, 4)
		local coils = {}
		for i = 1, 4 do
			coils[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 1.4, 1.4), color = STEEL, mat = "Metal", life = 2.2 })
		end
		-- sq = quanto e' schiacciata la molla (1 = normale), rise = quanto e' uscita da terra
		local st = { sq = 1, rise = 0, on = true }
		S.loop(function(dt, tt)
			if not (twin.Parent and st.on) then
				return false
			end
			local hgt = 2.4 * st.sq * st.rise
			for i = 1, 4 do
				if coils[i].Parent then
					coils[i].CFrame = CFrame.new(B + UP * (hgt * (i - 0.5) / 4 - 0.5 + st.rise * 0.5)) * CFrame.Angles(0, 0, math.pi / 2)
				end
			end
			S.place(twin, CFrame.lookAt(B + UP * (hgt + st.rise * 0.5 - 0.5), B + UP * (hgt + st.rise * 0.5 - 0.5) + d))
			return S.alive(rec)
		end, 2.2)
		S.anim(0.3, function(a)
			st.rise = S.ease.back(a)
		end)
		G.after(0.35, function()
			if not S.alive(rec) then
				return
			end
			S.warn(P, 3.5, 1.3, c)
			S.say(B + UP * 6, "BOING...", STEEL, 0.6)
			S.anim(0.8, function(a)
				st.sq = 1 - 0.65 * a + math.sin(a * 30) * 0.04
			end)
		end, "fenicottero carica")
		G.after(1.2, function()
			st.on = false
			for i = 1, 4 do
				local cl = coils[i]
				S.anim(0.15, function(a)
					if cl.Parent then
						cl.CFrame = CFrame.new(B + UP * (i * 1.4 * a)) * CFrame.Angles(0, 0, math.pi / 2)
					end
				end)
				S.fade(cl, 0.6)
			end
			if not (S.alive(rec) and twin.Parent) then
				S.remove(twin)
				return
			end
			S.show("label", B + UP * 5, { tx = "BOING!", c = cP })
			S.fly(twin, B + UP * 1.4, P + UP * h, 0.45, 10, function()
				if not twin.Parent then
					return
				end
				S.place(twin, CFrame.lookAt(P + UP * h, P + UP * h + d) * CFrame.Angles(0, 0, math.pi))
				G.after(0.9, function()
					S.fade(twin, 0.5)
				end, "fenicottero via")
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("label", P + UP * 6, { tx = "TOC!", c = cP, size = 1.3 })
				S.show("props", P + UP * 2, { mode = "wedge", c = cP, c2 = Color3.new(1, 1, 1), n = 14, size = 0.5 })
				S.fx("thud", { pos = P, r = 3.5 })
				S.hit(me, P, 3.8, 9 * k, { knock = 26, up = 12, stun = 0.5, fx = item.fx, bag = rec })
				S.say(P + UP * 5, "...SONO DI PLASTICA.", cP, 0.9)
			end, 1.5)
		end, "fenicottero lancio")
		G.after(2.8, function()
			rec.fenBusy = nil
		end, "fenicottero fine")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 40,
				pause = 0.5,
				next = G.now() + 0.6,
				fn = function(me, t)
					return boing(me, t, rec)
				end,
			}
		end,
	}
end
