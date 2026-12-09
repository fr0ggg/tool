-- PIGRIZIA (stella K, trappola): il divano comodissimo che fa sedere e addormentare resta. In piu' chi ci
-- sta sopra non ha nessuna voglia di alzarsi: dal divano esce una PINZA PRENDI-TUTTO allungabile che si
-- stende piano piano fino al nemico, con una pausa a meta' ("NON HO VOGLIA DI ALZARMI..."). "CLAC!": lo
-- pizzica e lo tira su... ma "UFF... PESA!", lo molla subito: "PLOF!", e lui si fa un pisolino dove cade.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(245, 150, 50)
	local GREY = Color3.fromRGB(175, 178, 185)
	local LILAC = Color3.fromRGB(190, 160, 240)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cH = item.colors[1] or Color3.fromRGB(120, 80, 50)
			local c = G.fxColor(item.fx, LILAC)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local A = S.ground(spot) + UP * 2.6
				local P = S.ground(e and G.pos(e) or (spot + dir * 12))
				local d = G.flatDir(A, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local handle = S.part({ size = Vector3.new(0.9, 1.7, 0.9), color = cH, life = 4 })
				local pole = S.part({ shape = "Cylinder", size = Vector3.new(1, 0.45, 0.45), color = GREY, mat = "Metal", life = 4 })
				local jawL = S.part({ size = Vector3.new(0.3, 0.6, 1.5), color = ORANGE, life = 4 })
				local jawR = S.part({ size = Vector3.new(0.3, 0.6, 1.5), color = ORANGE, life = 4 })
				-- f = quanto e' stesa la pinza (0..1), lift = quanto tira su, open = apertura delle ganasce
				local st = { f = 0.03, lift = 0, open = 0.6, droop = 0 }
				S.loop(function(dt, t)
					if not pole.Parent then
						return false
					end
					local T = A:Lerp(P + UP * 3.2, st.f) + UP * (st.lift - st.droop)
					if (T - A).Magnitude < 0.6 then
						T = A + d * 0.6
					end
					local cf = CFrame.lookAt(A, T)
					local len = (T - A).Magnitude
					pole.Size = Vector3.new(len, 0.45, 0.45)
					pole.CFrame = cf * CFrame.new(0, 0, -len / 2) * CFrame.Angles(0, math.pi / 2, 0)
					handle.CFrame = cf * CFrame.new(0, -0.5, 0.5)
					local tip = cf * CFrame.new(0, 0, -len)
					jawL.CFrame = tip * CFrame.new(-0.35, 0, 0) * CFrame.Angles(0, st.open, 0) * CFrame.new(0, 0, -0.7)
					jawR.CFrame = tip * CFrame.new(0.35, 0, 0) * CFrame.Angles(0, -st.open, 0) * CFrame.new(0, 0, -0.7)
					return t < 3.9
				end, 4)
				S.say(handle, "NON HO VOGLIA DI ALZARMI...", cH, 1.2)
				-- si stende piano, con la pausa pigra a meta'
				S.anim(1, function(a)
					if a < 0.4 then
						st.f = 0.03 + 0.47 * (a / 0.4)
					elseif a < 0.6 then
						st.f = 0.5
					else
						st.f = 0.5 + 0.5 * S.ease.out((a - 0.6) / 0.4)
					end
				end)
				S.seq({
					{ 0.45, function()
						S.warn(P, 3.5, 0.75, c)
						S.say(pole, "uff...", GREY, 0.5)
					end },
					{ 1.2, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.1, function(a)
							st.open = 0.6 * (1 - a)
						end)
						S.show("label", P + UP * 6, { tx = "CLAC!", c = ORANGE, size = 1.1 })
						S.hit(u, P, 3.5, 5 * k, { knock = 0, up = 20, stun = 0.6, fx = item.fx, bag = rec })
						S.anim(0.5, function(a)
							st.lift = 4 * S.ease.out(a)
						end)
					end },
					{ 1.75, function()
						S.say(jawL, "UFF... PESA!", ORANGE, 0.8)
						S.warn(P, 4.5, 0.65, c)
						st.droop = 0
						S.anim(0.25, function(a)
							st.droop = 1.2 * a
						end)
					end },
					{ 2.05, function()
						S.anim(0.15, function(a)
							st.open = 0.8 * a
						end)
					end },
					{ 2.4, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 5, { tx = "PLOF!", c = c, size = 1.3 })
						S.show("smoke", P + UP, { c = cH, n = 8 })
						local _, list = S.hit(u, P, 4.5, 7 * k, { knock = 8, fx = item.fx, bag = rec })
						for i = 1, #(list or {}) do
							S.status(list[i].u, "sleep", 1.2)
						end
						-- la pinza torna indietro, lentissima
						S.anim(1, function(a)
							st.f = 1 - 0.9 * a
							st.lift = 4 * (1 - a)
						end)
						S.say(handle, "...DOMANI.", cH, 0.9)
					end },
					{ 3.5, function()
						S.fade(handle, 0.35)
						S.fade(pole, 0.35)
						S.fade(jawL, 0.35)
						S.fade(jawR, 0.35)
					end },
				})
			end, "pigrizia")
		end,
	}
end
