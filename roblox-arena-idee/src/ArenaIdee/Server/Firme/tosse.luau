-- TOSSE (stella K, strike): il "coff coff" che spinge via e frastorna resta. In piu' sopra il nemico
-- compare una NUVOLETTA buffa con due occhietti (cerchio = avviso): "EHM EHM...", si schiarisce la voce
-- e a ogni colpetto si gonfia di piu', "coff", "COFF", "COFF!!". Poi il colpone: "COFFFF!", lo sbuffo lo
-- spinge via e la nuvoletta parte a zig zag come un palloncino che si sgonfia, finche' resta un "pff... SCUSATE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREY = Color3.fromRGB(215, 220, 215)
	local MINT = Color3.fromRGB(170, 230, 180)
	local EYE = Color3.fromRGB(30, 30, 35)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4
			rec.expires = G.now() + 4
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cG = item.colors[1] or GREY
			local c = G.fxColor(item.fx, item.colors[2] or MINT)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local look = G.flatDir(P, G.pos(u))
				if look.Magnitude < 0.1 then
					look = -dir
				end
				local puffs = {
					S.part({ shape = "Ball", size = Vector3.new(2.6, 2.2, 2.2), color = cG, life = 3 }),
					S.part({ shape = "Ball", size = Vector3.new(1.8, 1.6, 1.6), color = cG, life = 3 }),
					S.part({ shape = "Ball", size = Vector3.new(1.8, 1.6, 1.6), color = c, life = 3 }),
				}
				local eyes = {
					S.part({ shape = "Ball", size = Vector3.new(0.35, 0.5, 0.35), color = EYE, life = 3 }),
					S.part({ shape = "Ball", size = Vector3.new(0.35, 0.5, 0.35), color = EYE, life = 3 }),
				}
				local st = { pos = P + UP * 6, s = 0.2, wob = 0 }
				local OFF = { Vector3.new(0, 0, 0), Vector3.new(-1.4, -0.3, 0.2), Vector3.new(1.4, -0.2, -0.2) }
				S.loop(function(dt, t)
					if not puffs[1].Parent then
						return false
					end
					local cf = CFrame.lookAt(st.pos, st.pos + look) * CFrame.Angles(0, 0, math.sin(t * 9) * st.wob)
					for i = 1, 3 do
						puffs[i].CFrame = cf * CFrame.new(OFF[i] * st.s)
					end
					eyes[1].CFrame = cf * CFrame.new(Vector3.new(-0.5, 0.2, -1.05) * st.s)
					eyes[2].CFrame = cf * CFrame.new(Vector3.new(0.5, 0.2, -1.05) * st.s)
					return true
				end, 3)
				S.anim(0.3, function(a)
					st.s = 0.2 + 0.8 * S.ease.back(a)
				end)
				S.warn(P, 4, 1.35, c)
				S.say(st.pos + UP * 2, "EHM EHM...", cG, 0.6)
				local small = { { 0.45, "coff", 1.15 }, { 0.75, "COFF", 1.3 }, { 1.05, "COFF!!", 1.5 } }
				for i = 1, 3 do
					G.after(small[i][1], function()
						S.say(st.pos + UP * 2.5, small[i][2], c, 0.3)
						S.show("smoke", st.pos - UP, { c = cG, n = 2 + i })
						local s0 = st.s
						S.anim(0.15, function(a)
							st.s = s0 + (small[i][3] - s0) * a
						end)
					end, "tosse")
				end
				G.after(1.6, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 8, { tx = "COFFFF!", c = c, size = 1.5 })
					S.fx("poof", { c = cG, pos = P + UP * 2, r = 4.5 })
					local _, list = S.hit(u, P, 4, 9 * k, { knock = 20, up = 6, fx = item.fx, bag = rec })
					for i = 1, #list do
						S.status(list[i].u, "confuse", 1.5, 1, u)
					end
					-- si sgonfia a zig zag
					st.wob = 0.5
					local from = st.pos
					S.anim(0.9, function(a)
						local zig = Vector3.new(-look.Z, 0, look.X) * math.sin(a * math.pi * 5) * 3
						st.pos = from + zig + UP * (4 * a) - look * (6 * a)
						st.s = 1.5 - 1.3 * a
					end, function()
						S.say(st.pos, "pff... SCUSATE!", cG, 0.7)
						S.show("sparkle", st.pos, { c = c, n = 6 })
						for i = 1, 3 do
							S.fade(puffs[i], 0.3)
						end
						S.fade(eyes[1], 0.2)
						S.fade(eyes[2], 0.2)
					end)
				end, "tosse")
			end, "tosse")
		end,
	}
end
