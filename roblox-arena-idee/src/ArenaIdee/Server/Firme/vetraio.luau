-- VETRAIO (stella K, shoot): le bolle di vetro rovente partono come sempre. Al primo colpo e poi ogni
-- quattro sopra il nemico compare la lunga CANNA DA SOFFIO con la goccia di vetro arancione in punta:
-- "FUUUUH!", la goccia si gonfia in una bolla enorme che lo chiude dentro (cerchio d'avviso). Il vetro si
-- raffredda da arancione a trasparente, arriva la pinza del vetraio, "TIN!"... e la bolla va in mille
-- schegge: "CRASH!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local HOT = Color3.fromRGB(255, 130, 30)
	local COOL = Color3.fromRGB(190, 230, 255)
	local IRON = Color3.fromRGB(70, 70, 75)

	local function blow(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local hot = G.fxColor(item.fx, item.colors[2] or HOT)
		local cool = item.colors[1] or COOL
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local R = 4.2 * math.clamp(item.size or 1, 0.8, 1.3)
		local C = P + UP * 2.5
		local T = 2.8
		local pipeDir = (-d * 0.8 + UP).Unit
		local pipe = S.part({ size = Vector3.new(0.3, 0.3, 9), color = IRON, mat = "Metal", life = T,
			cf = CFrame.lookAt(C + pipeDir * (R + 4.5), C) })
		local glob = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = hot, neon = true, transp = 0.1, life = T,
			cf = CFrame.new(C + pipeDir * R) })
		S.say(pipe, "FUUUUH!", hot, 0.9)
		S.warn(P, R, 1.6, hot)
		S.anim(0.8, function(a)
			if not glob.Parent then
				return
			end
			local r = 1 + (R * 2 - 1) * S.ease.out(a)
			glob.Size = Vector3.new(r, r, r)
			glob.CFrame = CFrame.new(C + pipeDir * R * (1 - a))
			glob.Transparency = 0.1 + 0.45 * a
		end, function()
			if not glob.Parent then
				return
			end
			glob.Material = Enum.Material.Glass
			S.show("label", C + UP * (R + 1), { tx = "SI RAFFREDDA...", c = cool, size = 0.7 })
			S.fade(pipe, 0.3)
			S.anim(0.5, function(a)
				if glob.Parent then
					glob.Color = hot:Lerp(cool, a)
				end
			end)
		end)
		-- la pinza: due bracci che si chiudono sulla bolla
		local side = Vector3.new(-d.Z, 0, d.X)
		local jaws = {}
		for i = 1, 2 do
			jaws[i] = S.part({ size = Vector3.new(0.25, 0.25, 4), color = IRON, mat = "Metal", transp = 1, life = T })
		end
		G.after(1.0, function()
			S.anim(0.45, function(a)
				for i = 1, 2 do
					local s = (i == 1) and 1 or -1
					local tipP = C - d * R + side * s * 0.6 * (1 - a) + UP * 0.5
					local back = tipP - d * 3.6 + side * s * 0.8 + UP * 1.5
					if jaws[i].Parent then
						jaws[i].Transparency = 0
						jaws[i].CFrame = CFrame.lookAt((tipP + back) / 2, tipP)
					end
				end
			end, function()
				S.show("label", C - d * R + UP * 2, { tx = "TIN!", c = cool, size = 0.8 })
			end)
		end, "vetraio pinza")
		G.after(1.6, function()
			if not u.alive then
				return
			end
			S.remove(glob)
			S.remove(jaws[1])
			S.remove(jaws[2])
			S.show("label", C + UP * 3, { tx = "CRASH!", c = cool, size = 1.3 })
			S.show("props", C, { c = cool, n = 14, mode = "wedge" })
			S.show("sparkle", C, { c = hot, n = 12 })
			S.shake(P, 0.4)
			S.hit(u, P, R, 9 * k, { knock = 20, up = 10, slow = 1.2, fx = item.fx, bag = w })
		end, "vetraio crash")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			blow(ps, item, w)
		end,
	}
end
